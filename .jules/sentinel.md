## 2024-06-25 - [Option Injection in Process Command Execution]
**Vulnerability:** Option injection vulnerability in `SpotlightTool` via `mdfind` command where user input was passed as an argument. Even with `--` specified, `mdfind` doesn't treat `--` as an option terminator. So user could pass options like `-onlyin` by prefixing their input with `-`.
**Learning:** Some macOS CLI tools like `mdfind` do not support the POSIX `--` standard to signify the end of options. If user input starting with `-` is passed, the tool processes it as an option.
**Prevention:** Explicitly validate user input before passing it to `Process()` and reject inputs starting with `-` if the command doesn't support `--`.
