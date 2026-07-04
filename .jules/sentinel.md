## 2026-07-04 - Fix mdfind option injection vulnerability
**Vulnerability:** SpotlightTool was passing user input directly to `mdfind` in `task.arguments = ["--", input.query]`. If `input.query` started with `-`, it would be interpreted as an option because `mdfind` does not support the `--` terminator.
**Learning:** `mdfind` is a system command that does not interpret `--` as the end of options. Passing a user-provided string that begins with `-` causes option injection, leading to unpredictable command execution or information exposure.
**Prevention:** Explicitly validate that user-provided arguments do not start with a dash (`-`) when using `Process()` to execute system commands, especially for commands that do not support the `--` option terminator.
