## 2024-05-24 - mdfind Option Injection
**Vulnerability:** The `SpotlightTool` used `/usr/bin/mdfind` with user input. The code attempted to use `--` to terminate options, but `mdfind` does not support the `--` convention. This allowed option injection if a user provided a query starting with `-`.
**Learning:** Not all Unix commands support the standard `--` double-dash convention to terminate options. Blindly relying on it for commands like `mdfind` leaves the application vulnerable.
**Prevention:** Explicitly validate that user-provided arguments do not start with a dash (`-`) when passing them to commands that don't support `--`.
