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
        let trimmedQuery = input.query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedQuery.hasPrefix("-") {
            // Throw ToolError to gracefully fail and let LLM try again or notify user
            throw ToolError.inputInvalid(reason: "Search query cannot start with a dash to prevent option injection.", suggestion: "Remove the leading dash and try again.")
        }

        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/mdfind")
        task.arguments = [trimmedQuery]

        let pipe = Pipe()
        task.standardOutput = pipe

        let output = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<String, Error>) in
            // Must assign terminationHandler before calling run to avoid race condition
            task.terminationHandler = { _ in
                // Standard reading in terminationHandler
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                let resultString = String(data: data, encoding: .utf8) ?? ""
                continuation.resume(returning: resultString)
            }

            do {
                try task.run()
            } catch {
                task.terminationHandler = nil // Clean up on run failure
                continuation.resume(throwing: error)
            }
        }

        let files = output.components(separatedBy: "\n").filter { !$0.isEmpty }.prefix(10)

        if files.isEmpty {
            return "No files found matching '\(input.query)'."
        }
        return "Files found:\n" + files.joined(separator: "\n")
    }
}
#endif
