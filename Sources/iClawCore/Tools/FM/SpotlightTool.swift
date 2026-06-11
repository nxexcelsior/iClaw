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
            throw ToolError.inputInvalid(
                reason: "Invalid query: queries cannot start with a dash.",
                suggestion: "Please provide a valid search query without dash prefixes."
            )
        }

        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/mdfind")
        task.arguments = [trimmedQuery]

        let pipe = Pipe()
        task.standardOutput = pipe

        task.terminationHandler = { _ in } // optional cleanup
        try task.run()

        // Read data before waiting to prevent deadlocks if the output buffer fills up
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        task.waitUntilExit()
        let output = String(data: data, encoding: .utf8) ?? ""
        let files = output.components(separatedBy: "\n").filter { !$0.isEmpty }.prefix(10)

        if files.isEmpty {
            return "No files found matching '\(input.query)'."
        }
        return "Files found:\n" + files.joined(separator: "\n")
    }
}
#endif
