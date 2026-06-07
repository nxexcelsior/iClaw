## 2024-05-24 - [Option Injection in mdfind]
**Vulnerability:** SpotlightTool was vulnerable to option injection because it passed user input directly to `mdfind` using an invalid option terminator (`--`). This allowed a user to pass arbitrary options to `mdfind` (e.g., `-0`) and potentially execute unintended behaviour.
**Learning:** `mdfind` does not support the standard `--` option terminator, unlike many other UNIX commands. Therefore, passing user input directly as arguments can lead to option injection if the input starts with a dash (`-`).
**Prevention:** Explicitly validate that user-provided arguments do not start with a dash (`-`) before passing them to commands like `mdfind` that do not support `--`.
