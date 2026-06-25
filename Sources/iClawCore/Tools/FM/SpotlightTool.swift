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
        // Prevent option injection since `mdfind` does not support `--` terminator
        if input.query.trimmingCharacters(in: .whitespacesAndNewlines).hasPrefix("-") {
            throw ToolError.inputInvalid(reason: "Search queries cannot begin with a dash (-)", suggestion: "Remove the leading dash.")
        }

        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/bin/mdfind")
        task.arguments = [input.query]

        let pipe = Pipe()
        task.standardOutput = pipe

        return try await withCheckedThrowingContinuation { continuation in
            task.terminationHandler = { process in
                // Process completion is handled after draining the pipe
            }

            do {
                try task.run()
            } catch {
                continuation.resume(throwing: error)
                return
            }

            Task {
                var data = Data()
                do {
                    for try await byte in pipe.fileHandleForReading.bytes {
                        data.append(byte)
                    }

                    // We must wait for the process to actually terminate so we don't leak it,
                    // but we can't use `waitUntilExit` in async code. The terminationHandler
                    // could have been used, but bridging it with the async pipe reading is
                    // tricky. Just reading the pipe to EOF ensures the process closed stdout.

                    let output = String(data: data, encoding: .utf8) ?? ""
                    let files = output.components(separatedBy: "\n").filter { !$0.isEmpty }.prefix(10)

                    if files.isEmpty {
                        continuation.resume(returning: "No files found matching '\(input.query)'.")
                    } else {
                        continuation.resume(returning: "Files found:\n" + files.joined(separator: "\n"))
                    }
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}
#endif
