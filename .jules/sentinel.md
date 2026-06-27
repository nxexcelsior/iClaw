## 2024-10-24 - Process Option Injection Vulnerability
**Vulnerability:** User input passed to `mdfind` in `SpotlightTool.swift` allowed option injection if it started with a dash (`-`), bypassing the `--` terminator since `mdfind` doesn't fully support `--`.
**Learning:** Even when using `Process()` and passing arguments as an array, commands that don't correctly support the `--` option terminator can still interpret user input as options if the string begins with `-`.
**Prevention:** Explicitly validate user input provided to system commands (especially those not supporting `--`) to ensure it does not start with `-`.
