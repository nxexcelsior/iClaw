## 2024-05-24 - [mdfind Option Injection Vulnerability]
**Vulnerability:** Option injection in `SpotlightTool` via `mdfind` command where user input starting with `-` is parsed as an option instead of a search query, even when `--` is used.
**Learning:** `mdfind` does not support the standard `--` option terminator. Attempting to use `--` followed by user input starting with `-` will still cause `mdfind` to interpret the user input as a command-line option, leading to potential option injection.
**Prevention:** Explicitly validate that user-provided arguments do not start with a dash (`-`) before passing them to `Process()` when executing commands like `mdfind` that lack robust option terminator support.
