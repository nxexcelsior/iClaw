## 2025-01-24 - Prevent DNS-rebinding on local LLM connection
**Vulnerability:** Connection to local Ollama instance used `localhost` which is susceptible to DNS rebinding attacks.
**Learning:** Using `localhost` allows an attacker to control the resolution, potentially redirecting local requests to malicious servers.
**Prevention:** Always use the explicit loopback IP address `127.0.0.1` for local network connections to ensure they are securely confined.
