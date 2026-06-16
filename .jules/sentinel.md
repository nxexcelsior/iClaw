## 2025-02-14 - [DNS Rebinding] Fix Localhost Loopback Communication Vulnerability
**Vulnerability:** The application was using `localhost` instead of the explicit loopback IP address `127.0.0.1` when making network connections to local services (e.g., Ollama).
**Learning:** Using `localhost` relies on the system's DNS resolver, which can be vulnerable to DNS rebinding attacks or malicious local configurations where `localhost` could be redirected to an attacker-controlled external IP. This compromises secure confinement of local connections.
**Prevention:** Always use explicitly the loopback IP address `127.0.0.1` for establishing connections confined strictly to the local machine, circumventing the DNS resolution process entirely.
