## 2024-05-03 - [Fix `mdfind` Option Injection Vulnerability]
**Vulnerability:** The SpotlightTool passed user input directly to `mdfind` via `Process()`. Although the terminator `--` was used, certain commands like `mdfind` may ignore it, allowing inputs starting with dashes (`-`) to be parsed as options rather than queries.
**Learning:** System binaries may not universally respect `--` as an option terminator. Unsanitized user inputs can still trigger unexpected behavior or inject arbitrary options if they begin with a dash.
**Prevention:** Explicitly validate that user-provided arguments intended as search strings or parameters do not start with `-` before passing them to `Process()`.
