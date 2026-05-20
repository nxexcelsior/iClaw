## 2024-10-24 - [Option Injection in mdfind]
**Vulnerability:** SpotlightTool was using `Process` to execute `/usr/bin/mdfind` and attempting to use `--` as an option terminator to pass user input safely.
**Learning:** The `mdfind` command does not support the `--` option terminator. Because of this, it will interpret any dash-prefixed string as options even if passed at the end of the argument array. This leads to option injection vulnerabilities when untrusted input starts with `-`.
**Prevention:** Explicitly validate that user-provided arguments do not start with a dash (`-`) before passing them to commands that do not support `--`.
