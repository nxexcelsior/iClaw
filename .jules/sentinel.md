## 2024-05-16 - Prevent DNS rebinding vulnerability by using loopback IP
**Vulnerability:** The application used `localhost` for local network connections (e.g., `http://localhost:11434` for Ollama base URL), which can be susceptible to DNS rebinding or spoofing if the local resolver is compromised or incorrectly configured.
**Learning:** Using `localhost` instead of the explicit loopback IP `127.0.0.1` can lead to security vulnerabilities related to DNS resolution.
**Prevention:** Always explicitly use the loopback IP `127.0.0.1` rather than `localhost` to securely confine local network connections and avoid DNS-rebinding or spoofing vulnerabilities.
