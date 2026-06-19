#if os(macOS) && !MAS_BUILD
import Foundation
import FoundationModels

@Generable
struct SpotlightInput: ConvertibleFromGeneratedContent {
    @Guide(description: "Search query for finding files on the Mac")
    var query: String
}

struct SpotlightTool: Tool {
    typealias Arguments = SpotlightInput
    typealias Output = String

    let name = "spotlight"
    let description = "Search for files on the user's Mac using Spotlight. Use when the user asks about local files or documents."
    var parameters: GenerationSchema { Arguments.generationSchema }

    func call(arguments input: SpotlightInput) async throws -> String {
        guard !input.query.trimmingCharacters(in: .whitespaces).hasPrefix("-") else {
            throw ToolError.inputInvalid(reason: "Query cannot start with a dash to prevent option injection", suggestion: "Remove the leading dash")
        }

        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/mdfind")
        task.arguments = [input.query]

        let pipe = Pipe()
        task.standardOutput = pipe

        let lock = NSLock()
        var outputData = Data()

        // Setting a readability handler will incrementally buffer data on a background thread.
        pipe.fileHandleForReading.readabilityHandler = { handle in
            let available = handle.availableData
            lock.lock()
            outputData.append(available)
            lock.unlock()
        }

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            // Assign terminationHandler before run() to prevent race conditions.
            task.terminationHandler = { _ in
                pipe.fileHandleForReading.readabilityHandler = nil
                continuation.resume(returning: ())
            }
            do {
                try task.run()
            } catch {
                pipe.fileHandleForReading.readabilityHandler = nil
                continuation.resume(throwing: error)
            }
        }

        // Make sure all readability handler callbacks have finished, or any remaining data is read
        let remainingData = pipe.fileHandleForReading.readDataToEndOfFile()
        lock.lock()
        outputData.append(remainingData)
        let output = String(data: outputData, encoding: .utf8) ?? ""
        lock.unlock()
        let files = output.components(separatedBy: "\n").filter { !$0.isEmpty }.prefix(10)

        if files.isEmpty {
            return "No files found matching '\(input.query)'."
        }
        return "Files found:\n" + files.joined(separator: "\n")
    }
}
#endif
