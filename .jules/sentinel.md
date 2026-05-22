## 2024-05-18 - Option Injection Vulnerability in SpotlightTool
**Vulnerability:** Option injection vulnerability in `SpotlightTool.swift` where user input was passed as arguments to `mdfind` via `Process()`.
**Learning:** `mdfind` does not support the standard POSIX `--` option terminator. Passing user input that starts with `-` allows an attacker to inject arbitrary command-line options.
**Prevention:** Explicitly validate that user-provided arguments do not start with a dash (`-`) before passing them to `Process()`, especially for commands that do not support `--`.
