## 2024-05-18 - [Fix DNS Rebinding Vulnerability in Ollama Local Connections]
**Vulnerability:** Connecting to `localhost` for local services like Ollama (e.g., `http://localhost:11434`) allows for DNS rebinding attacks where an attacker can resolve `localhost` to a malicious IP or exploit the local service.
**Learning:** Hardcoding URLs with `localhost` introduces security risks for network communication in sandboxed applications, as DNS resolution can be spoofed or rebound.
**Prevention:** Explicitly use the loopback IP `127.0.0.1` instead of `localhost` to securely confine local network connections and bypass DNS resolution entirely.
