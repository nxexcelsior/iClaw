## 2024-05-24 - [CRITICAL] Fix Option Injection in SpotlightTool
**Vulnerability:** The `SpotlightTool` used user-provided queries directly as arguments to `mdfind` via `Process()`. This allowed option injection, as `mdfind` does not support the `--` option terminator and processes user input starting with `-` as a command-line option.
**Learning:** The use of `task.arguments = ["--", input.query]` is ineffective for `mdfind` because `mdfind` treats `--` as part of the query instead of a terminator. Even passing it without `--` allows inputs starting with `-` to be interpreted as options.
**Prevention:** Explicitly validate user input before passing it to `Process()`. Reject inputs that start with a dash (`-`) for commands that do not support standard option terminators.
