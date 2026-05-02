## 2024-06-25 - Prevent Option Injection in SpotlightTool
**Vulnerability:** Option injection vulnerability in SpotlightTool.swift where input.query is passed directly to Process arguments. Even though -- is used, mdfind may ignore it and treat arguments starting with - as options.
**Learning:** Certain executables like mdfind do not respect the -- option terminator.
**Prevention:** Validate user-provided arguments passed to system commands to ensure they do not start with -.
