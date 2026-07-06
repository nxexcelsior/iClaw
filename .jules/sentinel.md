## 2025-02-28 - Option Injection in mdfind via Process()
**Vulnerability:** SpotlightTool passed user input directly to `mdfind` which does not support the `--` option terminator. This allowed option injection if a user provided a query starting with `-`, potentially executing unintended searches or exposing files outside the intended scope.
**Learning:** When using Foundation.Process with command line tools that don't support `--` (like mdfind), user input starting with a dash can be interpreted as an option even when passed as a separate argument in the arguments array.
**Prevention:** Explicitly validate that user-provided arguments do not start with a dash (`-`) before passing them to Process, especially for tools lacking `--` support.
