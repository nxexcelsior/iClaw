## 2024-05-18 - Prevent mdfind option injection
**Vulnerability:** SpotlightTool passed arbitrary user input as arguments to `mdfind` without proper validation, leading to potential command option injection if the user input starts with a dash (`-`). `mdfind` does not support the `--` argument terminator.
**Learning:** MacOS native tools invoked via `Process()` that don't support standard option terminators (`--`) are vulnerable to option injection even if shell interpretation is bypassed.
**Prevention:** Explicitly validate that user-provided arguments do not start with a dash (`-`) before passing them to `Process()` arguments, particularly for tools lacking `--` support.
