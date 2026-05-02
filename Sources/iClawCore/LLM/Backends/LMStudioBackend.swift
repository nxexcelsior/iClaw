import Foundation
import os

/// LM Studio backend using the OpenAI compatible REST API.
public struct LMStudioBackend: LLMBackend, Sendable {

    public let displayName: String
    public let contextWindowTokens: Int
    public let supportsToolCalling = false
    public let isAFM = false

    private let baseURL: URL
    private let modelName: String
    private let session: URLSession

    public init(
        baseURL: URL,
        modelName: String,
        contextWindow: Int,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.modelName = modelName
        self.contextWindowTokens = contextWindow
        self.session = session

        // LM Studio often has long model names, extract a shorter one if possible
        let parts = modelName.split(separator: "/")
        let shortName = parts.last.map(String.init) ?? modelName
        self.displayName = "LM Studio/\(shortName)"
    }

    /// Convenience initializer from BackendConfig.
    public init(config: BackendConfig, session: URLSession = .shared) {
        self.init(
            baseURL: config.lmstudioURL,
            modelName: config.lmstudioModelName,
            contextWindow: config.lmstudioContextWindow,
            session: session
        )
    }

    // MARK: - LLMBackend

    public func generate(
        prompt: String,
        instructions: String?,
        temperature: Double?,
        maxTokens: Int?,
        sampling: LLMSamplingMode?
    ) async throws -> String {
        var messages: [[String: String]] = []

        if let instructions {
            messages.append(["role": "system", "content": instructions])
        }
        messages.append(["role": "user", "content": prompt])

        return try await chat(
            messages: messages,
            temperature: temperature,
            maxTokens: maxTokens,
            sampling: sampling
        )
    }

    public func generateJSON(
        prompt: String,
        instructions: String?,
        jsonSchema: String,
        maxTokens: Int?
    ) async throws -> String {
        var messages: [[String: String]] = []

        let systemContent = [
            instructions,
            "You MUST respond with ONLY valid JSON matching this schema. No markdown, no explanation, just the JSON object.",
            "Schema: \(jsonSchema)"
        ].compactMap { $0 }.joined(separator: "\n\n")

        messages.append(["role": "system", "content": systemContent])
        messages.append(["role": "user", "content": prompt])

        // LM Studio / OpenAI supports json_schema via response_format but it might not be perfect for every local model.
        // We'll pass a simpler {"type": "json_object"} to trigger json mode.
        let formatParam: [String: Any] = ["type": "json_object"]

        return try await chat(
            messages: messages,
            responseFormat: formatParam,
            temperature: 0,
            maxTokens: maxTokens,
            sampling: .greedy
        )
    }

    public func estimateTokens(for text: String) -> Int {
        AppConfig.estimateTokens(for: text)
    }

    public func prewarm(promptPrefix: String?) async {
        // No-op
    }

    // MARK: - OpenAI REST API

    private func chat(
        messages: [[String: String]],
        responseFormat: [String: Any]? = nil,
        temperature: Double? = nil,
        maxTokens: Int? = nil,
        sampling: LLMSamplingMode? = nil
    ) async throws -> String {
        let url = baseURL.appendingPathComponent("chat/completions")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 120

        var body: [String: Any] = [
            "model": modelName,
            "messages": messages,
            "stream": false
        ]

        if let maxTokens {
            body["max_tokens"] = maxTokens
        }

        if let responseFormat {
            body["response_format"] = responseFormat
        }

        switch sampling {
        case .none:
            if let temperature {
                body["temperature"] = temperature
            }
        case .greedy:
            body["temperature"] = 0.0
            body["top_p"] = 0.0
        case .random(let top, let seed):
            if let top {
                // OpenAI API doesn't use top_k directly, usually uses top_p or you just leave it to default.
                // We'll ignore top_k mapping for OpenAI standard unless we have to.
            }
            if let seed {
                body["seed"] = Int(truncatingIfNeeded: seed)
            }
            if let temperature {
                body["temperature"] = temperature
            }
        }

        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw LLMAdapterError.generationFailed("LM Studio: invalid response")
        }

        guard http.statusCode == 200 else {
            let errorBody = String(data: data, encoding: .utf8) ?? "unknown"
            Log.model.warning("LM Studio API error \(http.statusCode): \(errorBody)")
            throw LLMAdapterError.generationFailed("LM Studio returned HTTP \(http.statusCode): \(errorBody)")
        }

        let decoded = try JSONDecoder().decode(ChatResponse.self, from: data)
        guard let content = decoded.choices.first?.message.content else {
            throw LLMAdapterError.generationFailed("LM Studio: missing content in response")
        }
        return content
    }

    // MARK: - Response Types

    private struct ChatResponse: Decodable {
        let choices: [Choice]
    }

    private struct Choice: Decodable {
        let message: ChatMessage
    }

    private struct ChatMessage: Decodable {
        let role: String
        let content: String
    }
}
