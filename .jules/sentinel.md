## 2024-05-24 - Option Injection in mdfind
**Vulnerability:** SpotlightTool was vulnerable to option injection because `mdfind` does not support the `--` option terminator, and user input could be prefixed with a dash to pass arbitrary options to `mdfind`.
**Learning:** `mdfind` handles arguments uniquely and even if an argument array passes `--` before the query, it interprets subsequent dash-prefixed arguments as options instead of throwing an error or parsing them as query strings.
**Prevention:** Explicitly validate that user-provided arguments do not start with a dash (`-`) before passing them to `Process()` when using commands that do not strictly honor `--` option terminators.
