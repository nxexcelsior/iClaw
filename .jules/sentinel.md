## 2024-03-21 - [CRITICAL] Command Option Injection in SpotlightTool
**Vulnerability:** The `SpotlightTool` passed user-controlled queries directly to `/usr/bin/mdfind`. Because `mdfind` does not support the `--` argument terminator to separate options from operands, an attacker could supply a query starting with a dash (e.g., `-name`) to inject arbitrary options into the command.
**Learning:** Even when attempting to use defensive measures like passing arguments array instead of shell strings, if the executable does not support standard POSIX `--` terminator logic, options can still be injected via operands.
**Prevention:** Explicitly validate that user-provided arguments intended as operands do not start with a dash (`-`) before passing them to the process.
