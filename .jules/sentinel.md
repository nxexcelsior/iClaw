## 2024-03-24 - mdfind Option Injection Vulnerability
**Vulnerability:** SpotlightTool was vulnerable to option injection because `mdfind` does not support the `--` option terminator. A query starting with a dash (e.g., `-name`) would be parsed as options by `mdfind`.
**Learning:** System commands invoked via `Process` without support for the `--` terminator are inherently vulnerable to option injection even if parameters are strictly passed via `arguments` array.
**Prevention:** Always explicitly validate that user-provided arguments do not start with a dash (`-`) for tools that don't support `--` or similar terminators.
