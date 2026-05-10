## 2025-02-27 - Fix DNS Rebinding Vulnerability in Localhost Connections
**Vulnerability:** Connecting to `localhost` instead of the explicit loopback IP address `127.0.0.1` for local network services (like Ollama).
**Learning:** Using `localhost` can be vulnerable to DNS rebinding or spoofing attacks where `localhost` could be maliciously resolved to an unintended IP address. Hardcoding `127.0.0.1` directly prevents the system from performing DNS resolution for local connections.
**Prevention:** To securely confine local network connections, always use the explicit loopback IP address `127.0.0.1` instead of `localhost`.
