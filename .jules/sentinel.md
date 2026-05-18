## 2024-05-15 - [Option Injection in Process Execution]
**Vulnerability:** Option injection vulnerability found in `SpotlightTool.swift` where user input was directly passed to `mdfind` after an unsupported `--` terminator.
**Learning:** Some command-line utilities like `mdfind` do not respect `--` as an end-of-options marker. Passing user input that starts with a dash (`-`) can allow attackers to inject arbitrary command-line options.
**Prevention:** Explicitly validate user-provided arguments intended for commands that don't support `--` and ensure they do not start with a dash before passing them to `Process()`.
