## 2024-06-29 - [Fix DNS-rebinding vulnerability in local LLM connections]
**Vulnerability:** Connecting to the local LLM server using `http://localhost:11434` is susceptible to DNS spoofing/rebinding attacks where `localhost` could be resolved to a malicious IP.
**Learning:** Using domain names like `localhost` can be intercepted or misconfigured, leading to local network connections being routed insecurely.
**Prevention:** To securely confine local network connections and avoid DNS-rebinding or spoofing vulnerabilities, explicitly use the loopback IP `127.0.0.1` rather than `localhost` (e.g., `http://127.0.0.1:11434` for Ollama).
