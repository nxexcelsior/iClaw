## 2026-06-26 - [CRITICAL] Fix FTS5 SQL injection vulnerability
**Vulnerability:** Manual FTS5 string sanitization via replacing special characters is highly prone to bypasses, which can lead to FTS syntax crashes or SQLite injection vulnerabilities.
**Learning:** SQLite's FTS5 engine has complex syntax that is hard to sanitize manually. Attempting to filter out characters like `*`, `"`, etc., is insufficient for secure queries.
**Prevention:** Always use GRDB's built-in, secure `FTS5Pattern(matchingAllPrefixesIn:)` or similar constructors instead of manual string sanitization for FTS5 queries.
