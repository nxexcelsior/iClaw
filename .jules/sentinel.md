## 2024-06-02 - Prevent option injection in mdfind command
**Vulnerability:** The SpotlightTool passed user-provided queries directly to `mdfind` via `Process()`. Since `mdfind` does not support the `--` option terminator, queries starting with a dash (`-`) could be evaluated as command-line options, leading to option injection vulnerabilities.
**Learning:** Even when passing arguments as an array to `Process()`, commands that do not support `--` can still misinterpret arguments starting with `-` as options rather than positional arguments.
**Prevention:** Explicitly validate that user-provided arguments do not start with a dash (`-`) before passing them to system commands like `mdfind`, and reject invalid inputs using appropriate domain errors (e.g., `ToolError.inputInvalid`).
