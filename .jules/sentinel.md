## 2025-02-14 - Fix DNS Rebinding Vulnerability with localhost

**Vulnerability:** The application was using `http://localhost:11434` for communicating with the local Ollama backend, which could be exploited through DNS rebinding attacks to interact with unauthorized services.
**Learning:** Using the hostname `localhost` is vulnerable to DNS rebinding attacks because it relies on the DNS resolver, which could potentially be poisoned or manipulated to resolve to an attacker-controlled IP.
**Prevention:** Always use the explicitly loopback IP address `127.0.0.1` instead of `localhost` when referring to local services, which avoids DNS resolution completely and enforces strict confinement to the local network.
