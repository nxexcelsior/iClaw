## 2026-05-14 - Fix option injection vulnerability in `mdfind` wrapper
**Vulnerability:** Option injection in `SpotlightTool` allowing arbitrary arguments to be passed to `mdfind`.
**Learning:** Even when passing arguments via array in Swift's `Process` (which prevents traditional command injection), tools like `mdfind` that do not properly honor the `--` option terminator can still be exploited if user input starts with a dash.
**Prevention:** Explicitly validate that user-provided arguments intended as positionals/values do not start with a dash (`-`) before passing them to the process.
