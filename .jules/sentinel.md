
## 2024-05-18 - Option Injection via `mdfind`
**Vulnerability:** Command option injection via user input starting with a dash passed to `mdfind` in `SpotlightTool.swift`.
**Learning:** `mdfind` does not support the standard `--` option terminator. Passing an arbitrary string prefixed with a dash will cause `mdfind` to interpret it as an option instead of a query, even if it is the last argument.
**Prevention:** Explicitly validate user-provided arguments passed to commands that do not support `--` to ensure they do not start with a dash (`-`).
