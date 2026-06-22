## 2024-06-25 - [DNS Rebinding Risk with Localhost]
**Vulnerability:** Found uses of "localhost" (e.g. `http://localhost:11434`) for local LLM proxy/backend connections instead of `127.0.0.1`.
**Learning:** Using "localhost" can be insecure as DNS rebinding attacks could resolve "localhost" to an external IP, potentially exposing local network connections or routing local requests to malicious external servers. Memory notes indicate we should explicitly use loopback IP.
**Prevention:** Always hardcode `127.0.0.1` for local network bounds and connections rather than `localhost` to ensure secure confinement.
