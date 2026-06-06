## 2024-05-24 - Option Injection in mdfind via Process()
**Vulnerability:** The `SpotlightTool` passed user-controlled queries starting with a dash (`-`) to `/usr/bin/mdfind` via `Process()`. Even with the `--` option terminator present, `mdfind` misinterprets dash-prefixed strings as command-line options.
**Learning:** Some macOS command-line tools like `mdfind` do not respect the standard POSIX `--` option terminator, allowing option injection even when arguments are passed as separate array elements to `Process()`.
**Prevention:** Explicitly validate user-provided arguments intended for `mdfind` to ensure they do not start with a dash (`-`) before execution.
