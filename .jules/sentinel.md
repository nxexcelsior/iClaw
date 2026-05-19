## 2024-10-18 - Fix SQLite FTS5 injection vulnerability
**Vulnerability:** Manual string sanitization for SQLite FTS5 `MATCH` queries is prone to syntax errors or potential injection, as users can pass specially crafted queries with FTS5 special characters.
**Learning:** The previous implementation manually removed quotes and asterisks and built the search terms with `*` suffix. GRDB provides built-in `FTS5Pattern` structures designed specifically to avoid these issues.
**Prevention:** For secure GRDB FTS5 queries, rely on built-in `FTS5Pattern` structures (e.g., `FTS5Pattern(matchingAllPrefixesIn:)` or `FTS5Pattern(matchingAnyTokenIn:)`) rather than manual string sanitization to prevent FTS injection vulnerabilities and SQLite syntax crashes.
