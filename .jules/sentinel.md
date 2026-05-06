## 2024-05-06 - [Prevent DNS Rebinding in Local API Calls]
**Vulnerability:** The application used `http://localhost:11434` for Ollama API calls. This is vulnerable to DNS rebinding or spoofing, which could redirect local API requests to an attacker-controlled service.
**Learning:** Hardcoding `localhost` for local connections relies on system DNS resolution, which could be exploited in certain environments to hijack connections meant for local services.
**Prevention:** To securely confine local network connections and avoid DNS-rebinding or spoofing vulnerabilities, explicitly use the loopback IP `127.0.0.1` rather than `localhost`.
