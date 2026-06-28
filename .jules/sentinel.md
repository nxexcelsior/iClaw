## 2026-06-28 - [Localhost DNS Rebinding Vulnerability]
**Vulnerability:** Connecting to `localhost` rather than `127.0.0.1` when setting up local server URLs (e.g., Ollama at `http://localhost:11434`) allows for DNS-rebinding attacks where `localhost` could be spoofed or redirected.
**Learning:** Using `localhost` creates a dependency on system DNS resolution, which could be compromised in sandboxed or untrusted environments. Relying on explicit IP addressing like `127.0.0.1` ensures that the connection is correctly routed to the loopback interface, mitigating spoofing.
**Prevention:** Always hardcode explicit loopback IP addresses (like `127.0.0.1`) instead of using `localhost` strings when establishing local network connections to background processes or services.
