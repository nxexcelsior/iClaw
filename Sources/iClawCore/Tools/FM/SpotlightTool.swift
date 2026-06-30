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
        // Prevent option injection (mdfind doesn't support --)
        guard !input.query.trimmingCharacters(in: .whitespaces).hasPrefix("-") else {
            throw ToolError.inputInvalid(
                reason: "Search queries cannot start with a dash to prevent command option injection.",
                suggestion: "Remove the leading dash or enclose the query in quotes."
            )
        }

        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/mdfind")
        task.arguments = [input.query]

        let pipe = Pipe()
        task.standardOutput = pipe

        try task.run()

        // Read pipe data before waitUntilExit to prevent deadlocks when output is large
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
