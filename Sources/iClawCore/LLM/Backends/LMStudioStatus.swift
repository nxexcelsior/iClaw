import Foundation
import Network
import os
#if os(macOS)
import AppKit
#endif

/// Health check and auto-detection for LM Studio.
///
/// Detection chain: running -> best available model.
/// Uses direct HTTP calls to the LM Studio REST API (OpenAI compatible format).
public actor LMStudioStatus {

    public static let shared = LMStudioStatus()

    /// LM Studio server health state.
    public enum Health: Sendable, Equatable {
        case notRunning
        case running(models: [LMStudioModel])
        case unreachable(reason: String)
    }

    /// Result of auto-detection: the best model to use and its context window.
    public struct DetectedModel: Sendable, Equatable {
        public let name: String
        public let contextWindow: Int
    }

    /// A locally-installed LM Studio model.
    public struct LMStudioModel: Sendable, Identifiable, Equatable, Hashable {
        public var id: String { name }
        public let name: String          // e.g. "llama-3.2-1b-instruct"
    }

    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    // MARK: - Public API

    /// Runs the health check against the given base URL.
    public func check(baseURL: URL) async -> Health {
        guard isProcessRunning() else { return .notRunning }

        // Quick TCP probe
        let port = NWEndpoint.Port(rawValue: UInt16(baseURL.port ?? 1234)) ?? 1234
        guard await isServerListening(port: port) else { return .notRunning }

        do {
            let models = try await fetchModels(baseURL: baseURL)
            return .running(models: models)
        } catch {
            return .unreachable(reason: "Server running but failed to list models: \(error.localizedDescription)")
        }
    }

    /// Auto-detects the best LM Studio model to use.
    public func autoDetect(baseURL: URL? = nil) async -> DetectedModel? {
        let finalURL = baseURL ?? BackendConfig.current.lmstudioURL
        let health = await check(baseURL: finalURL)
        guard case .running(let models) = health, !models.isEmpty else { return nil }

        // LM Studio /v1/models returns the currently loaded models.
        // We pick the first one, or use preference ranking.
        let best = pickBestModel(from: models)

        // Context window is not easily available in the OpenAI-style API unless we fetch model details
        // For now, we will default to 8192 as LM Studio handles its own context limits nicely
        return DetectedModel(name: best.name, contextWindow: 8192)
    }

    /// Whether LM Studio server process is currently running.
    public nonisolated var isAvailable: Bool {
        isProcessRunning()
    }

    // MARK: - Layer 1: Installation / Running Check

    /// Checks if the LM Studio app or CLI server process is currently running.
    private nonisolated func isProcessRunning() -> Bool {
        #if os(macOS)
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        task.arguments = ["-i", "lmstudio"]
        task.standardOutput = FileHandle.nullDevice
        task.standardError = FileHandle.nullDevice
        do {
            try task.run()
            task.waitUntilExit()
            if task.terminationStatus == 0 { return true }
        } catch {}

        // Sometimes it's called lms or LM Studio
        let task2 = Process()
        task2.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        task2.arguments = ["-i", "LM Studio"]
        task2.standardOutput = FileHandle.nullDevice
        task2.standardError = FileHandle.nullDevice
        do {
            try task2.run()
            task2.waitUntilExit()
            return task2.terminationStatus == 0
        } catch {
            return false
        }
        #else
        return false
        #endif
    }

    /// Quick TCP probe to check if a port is accepting connections.
    private nonisolated func isServerListening(port: NWEndpoint.Port) async -> Bool {
        await withCheckedContinuation { continuation in
            let resumed = OSAllocatedUnfairLock(initialState: false)

            let connection = NWConnection(
                host: .ipv4(.loopback),
                port: port,
                using: .tcp
            )

            nonisolated(unsafe) let timeout = DispatchWorkItem { [connection] in
                connection.cancel()
                guard !resumed.withLock({ let v = $0; $0 = true; return v }) else { return }
                continuation.resume(returning: false)
            }
            DispatchQueue.global().asyncAfter(deadline: .now() + 0.5, execute: timeout)

            connection.stateUpdateHandler = { [connection] state in
                switch state {
                case .ready:
                    timeout.cancel()
                    connection.cancel()
                    guard !resumed.withLock({ let v = $0; $0 = true; return v }) else { return }
                    continuation.resume(returning: true)
                case .failed, .cancelled:
                    timeout.cancel()
                    connection.cancel()
                    guard !resumed.withLock({ let v = $0; $0 = true; return v }) else { return }
                    continuation.resume(returning: false)
                default:
                    break
                }
            }
            connection.start(queue: .global())
        }
    }

    // MARK: - Layer 2: Model List

    /// GET /v1/models — returns loaded models.
    private func fetchModels(baseURL: URL) async throws -> [LMStudioModel] {
        let url = baseURL.appendingPathComponent("models")
        var request = URLRequest(url: url)
        request.timeoutInterval = 5

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw LMStudioError.serverError
        }
        let decoded = try JSONDecoder().decode(ModelsResponse.self, from: data)
        return decoded.data.map { model in
            LMStudioModel(name: model.id)
        }
    }

    // MARK: - Model Preference Ranking

    /// Picks the best model from the list.
    private nonisolated func pickBestModel(from models: [LMStudioModel]) -> LMStudioModel {
        let preferred = [
            "qwen2.5-coder", "qwen3", "codellama", "deepseek-coder",
            "codegemma", "qwen2.5", "llama-3", "mistral", "gemma"
        ]
        for prefix in preferred {
            if let match = models.first(where: { $0.name.lowercased().contains(prefix) }) {
                return match
            }
        }
        return models[0]
    }

    // MARK: - Response Types

    private struct ModelsResponse: Decodable {
        let data: [ModelData]
    }

    private struct ModelData: Decodable {
        let id: String
    }

    private enum LMStudioError: Error {
        case serverError
    }
}
