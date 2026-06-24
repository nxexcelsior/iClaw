## 2026-06-24 - Option Injection in mdfind via Process()
**Vulnerability:** The `SpotlightTool` passed unsanitized user input directly to the `mdfind` command. Because `mdfind` does not support the `--` option terminator, an attacker or user could pass a query starting with `-` (e.g., `-name`) to execute unintended arguments or inject options.
**Learning:** Even though `task.arguments` safely passes arguments as a single unit without shell evaluation, option-parsing by the target executable can still interpret dash-prefixed strings as flags rather than positional arguments.
**Prevention:** Always validate that user-provided arguments do not start with a dash (`-`) when executing system commands that do not support the `--` option terminator.
