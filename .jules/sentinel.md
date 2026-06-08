## 2024-06-08 - Option Injection via `Process()` arguments and `mdfind`
**Vulnerability:** The `SpotlightTool` passes user input (`input.query`) directly as an argument to `mdfind` using `Process()`. Even though arguments are passed as an array (bypassing shell evaluation), `mdfind` parses any argument starting with `-` as an option. The use of `--` does not successfully terminate options for `mdfind`.
**Learning:** Passing user input to command-line tools can result in option injection if the tool does not correctly implement `--` (end of options marker) and the user input starts with `-`.
**Prevention:** Explicitly trim user input and validate that it does not start with a `-` before passing it as an argument to CLI tools via `Process()`.
