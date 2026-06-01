## 2026-06-01 - [CRITICAL] Prevent Option Injection in mdfind
**Vulnerability:** Option injection vulnerability in `SpotlightTool.swift` allowing malicious options to be passed to `/usr/bin/mdfind`.
**Learning:** `mdfind` does not support the `--` option terminator. Passing user input that starts with `-` as arguments to `Process()` allows the user to inject arbitrary options, potentially leading to unintended command execution or behavior.
**Prevention:** Explicitly validate that user-provided arguments do not start with a dash (`-`) before passing them to commands executed via `Process()`, especially for commands like `mdfind` that lack `--` support.
