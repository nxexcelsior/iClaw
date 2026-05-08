## 2024-05-24 - [Localhost Loopback Security]
**Vulnerability:** Use of `localhost` for local network connections (e.g. `http://localhost:11434` for Ollama).
**Learning:** Using `localhost` can be vulnerable to DNS rebinding or spoofing attacks. It's safer to explicitly use the loopback IP `127.0.0.1`. The system memory mentions this specific requirement.
**Prevention:** Always use `127.0.0.1` instead of `localhost` when configuring local network connections to prevent DNS-related vulnerabilities.
