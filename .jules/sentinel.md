## 2024-05-07 - [FTS5 Injection Vulnerability]
**Vulnerability:** The `searchMemoriesText` function in `DatabaseManager.swift` constructed an FTS5 search query using manual string manipulation to strip special characters and append prefix matching.
**Learning:** Manual string sanitization is incomplete and error-prone, leaving the application open to FTS injection vulnerabilities or SQLite syntax crashes.
**Prevention:** Rely on built-in `FTS5Pattern` structures (e.g., `FTS5Pattern(matchingAllPrefixesIn:)`) provided by GRDB to safely generate robust matching patterns.
