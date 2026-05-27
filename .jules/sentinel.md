## 2024-05-27 - [Fix DNS rebinding vulnerability in local API URLs]
**Vulnerability:** Use of `localhost` hostname in Ollama API URLs instead of `127.0.0.1`.
**Learning:** Depending on `localhost` for local service connections introduces a DNS rebinding/spoofing vulnerability as the host resolution could be manipulated.
**Prevention:** Always use the loopback IP address `127.0.0.1` explicitly for local network connections to bypass DNS resolution entirely.