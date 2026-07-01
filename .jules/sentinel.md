## 2024-05-18 - [Option Injection and Pipe Deadlocks]
**Vulnerability:** Option injection in `mdfind` and potential pipe deadlocks when executing commands via `Process()`.
**Learning:** Commands like `mdfind` do not support the standard `--` option terminator, leading to arbitrary option injection when the input string starts with a dash (`-`). Also, combining `process.waitUntilExit()` before reading `process.standardOutput` via `readDataToEndOfFile()` can cause the `Process()` to deadlock if the output pipe buffer fills up, blocking both the parent process and the child from continuing.
**Prevention:**
1. Always validate that user-provided arguments do not start with a dash (`-`) for commands that don't support the `--` option terminator. E.g., `if trimmedQuery.hasPrefix("-") { throw ToolError.inputInvalid(...) }`.
2. Always read from standard output pipes (e.g., `readDataToEndOfFile()`) *before* calling `waitUntilExit()` on a `Process()`, to prevent the child process from hanging indefinitely on a full output buffer.
