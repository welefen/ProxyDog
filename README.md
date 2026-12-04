# ProxyDog

**English** | [简体中文](README.zh-CN.md)

A native, lightweight HTTP/HTTPS debugging proxy for macOS that works out of the box: see which app each request came from, decrypt HTTPS with one click and read the decoded body, inspect WebSocket messages, rewrite traffic, pause requests with breakpoints, route through SOCKS5 or an existing VPN proxy, and analyze the current traffic with mainstream LLM providers (failed requests, uploaded screenshots and other privacy leaks) — all in one window.

[![Download ProxyDog for macOS](https://img.shields.io/badge/Download-ProxyDog%201.0.3%20for%20macOS-2ea44f?logo=apple&logoColor=white)](https://github.com/welefen/ProxyDog/raw/master/updates/ProxyDog-1.0.3.zip)

Also available as a [DMG disk image](https://github.com/welefen/ProxyDog/raw/master/updates/ProxyDog-1.0.3.dmg).

## Features

- **HTTP / HTTPS capture**: a local proxy listens on `127.0.0.1:8888` and decrypts TLS (MITM) using a locally generated root certificate, showing plain and encrypted traffic side by side. HTTP/2 is negotiated via ALPN and labelled (`HTTP/2`) in the inspector.
- **HTTP/2 support**: browsers talk HTTP/2 to ProxyDog (multiplexed streams, one record per stream) while upstream connections use HTTP/1.1 (the same downgrade strategy Charles uses), so requests, responses and compressed bodies on h2 sites are captured in full.
- **Live request list**: method, status, size, duration and protocol icons; the sidebar groups traffic by **Client** and **Domain** (clients show their app icon, domains show site favicons with parent-domain and globe fallbacks; favicon fetching reuses the configured upstream or system proxy so VPN-only sites still get icons). Failed requests and pinned requests are marked.
- **Request inspector**: Overview (URL, client, timing, size, decryption state), Headers (request/response with copy), Body (JSON tree, text, image preview, binary hex, Pretty/Raw; `multipart/form-data` is parsed into fields/files with inline image previews and save buttons), Messages (WebSocket frames).
- **WebSocket debugging**: captures the 101 upgrade and parses frames in both directions (text/binary/ping/pong/close, fragmented messages reassembled); `wss://` is decrypted automatically. The Messages tab appends frames live with previews and full payloads.
- **Request attribution**: figures out which local process opened each connection via `libproc` and shows the app name, PID/path and the original User-Agent in the inspector.
- **Search and filters**: full-text search, per-domain filtering, Chrome DevTools-style type chips (Fetch/XHR, Doc, CSS, JS, Font, Img, Media, Manifest, Socket, Wasm, Other, File, Error), pause/resume, clear, delete single rows and pinning.
- **Rewrite rules**: no-code static rules evaluated as traffic flows: redirect, replace request, replace response, modify request, modify response (URL regex/substring plus optional HTTP method). Applies to both HTTP/1.1 and HTTP/2 traffic.
- **Breakpoints**: pause matching requests before they are forwarded or responses before they are written, edit the body in a modal editor, then resume or drop. One-shot, so other traffic keeps flowing.
- **AI analysis**: the AI toolbar button analyzes the current list for failed requests, slow responses, large bodies, plaintext HTTP and repeated calls, with a model-written summary. On first use pick a provider (OpenAI / DeepSeek / Doubao / Kimi / Qwen / Zhipu GLM / SiliconFlow / OpenRouter / Anthropic / Gemini / custom OpenAI-compatible endpoint) and enter an API key, or configure it in Settings → AI; later clicks analyze immediately. The analysis prompt is editable and you can choose how many requests to analyze, attach uploaded images, and include form values; by default it focuses on failed requests, screenshots or private images in uploads, app lists and other privacy data. The API key is stored locally in preferences.
- **Export / import**: HAR 1.2 export and import (open HAR files from Chrome, Charles, Proxyman and inspect them like live traffic), plus “copy as cURL”.
- **HTTP proxy**: one switch to set/clear the macOS system HTTP/HTTPS proxy (requires admin authorization).
- **Upstream proxies (proxy chaining)**: chain outbound traffic through an existing HTTP or SOCKS5 proxy such as a local VPN client; decryption and VPN egress work at the same time. HTTP and SOCKS5 upstreams are stored and switched independently, one per entry point.
- **LAN device access**: when “Allow LAN devices” is on the proxy listens on `0.0.0.0` so other devices on the same network can use this Mac as their HTTP proxy. Settings shows the proxy address, a QR code and the certificate download URL (`http://<LAN IP>:8888/ca.cer`); captured requests are labelled “LAN device (IP)” and can be filtered per device.
- **SOCKS5 listener**: an extra listener on `127.0.0.1:8889` (configurable) lets SOCKS5-only apps such as Telegram be captured and decrypted.
- **Appearance and language**: light-first design with a complete dark mode following the system by default; built-in 简体中文 and English (follows the system language, switchable in Settings with an automatic restart).
- **Auto-update**: checks the manifest (`updates/latest.json`) on GitHub in the background after launch, downloads the ZIP, verifies its SHA-256 plus bundle identifier/version, then installs in place with one “Install and restart” click. “Check for Updates…” in the app menu triggers a manual check; development builds under `build/` opt out automatically.

## Screenshots

Main window: domains on the left, search + Chrome-style type chips + request list in the middle (each row starts with the app icon that made the request), inspector on the right.

![Request list](Docs/screenshots/en/main-window.png)

Body inspector: JSON tree with Pretty/Raw toggle.

![Request detail](Docs/screenshots/en/request-body.png)

Type filter: Chrome DevTools-style chips for Fetch/XHR, Doc, CSS, JS, Font, Img, Media, Manifest, Socket, Wasm, Other, File (uploads) and Error.

![Type filter](Docs/screenshots/en/type-filter.png)

WebSocket messages: the 101 handshake, both directions and payload previews (text/JSON/binary hex).

![WebSocket](Docs/screenshots/en/websocket.png)

AI analysis: configure a mainstream LLM provider, review the prompt and options, then let the model inspect failed requests, uploaded images, form values and other privacy leaks.

![AI analysis](Docs/screenshots/en/ai-analysis.png)

Settings: a sidebar with Connection (HTTP proxy, port, upstream proxies, environment proxy injection, SOCKS5, SSL & certificate), Rules, AI and Appearance.

![Settings](Docs/screenshots/en/settings.png)

First launch: install the root certificate, confirm the proxy address and optionally set the system proxy on a single page.

![Onboarding](Docs/screenshots/en/onboarding.png)

## Language

The UI ships with English and Simplified Chinese, following the system language by default. Switch between “Follow system / 简体中文 / English” in Settings → Appearance → Language; the app restarts to apply it. All strings live in `.strings` fragments under `Resources/Localization/`; add both languages and verify with `python3 scripts/check_localization.py`.

## Requirements

- macOS 14 or newer, on Apple Silicon or Intel (release builds ship a universal binary)
- Xcode Command Line Tools (`xcode-select --install`), Swift 5.9+; a full Xcode installation is not required

## Build and run

```bash
# Build a double-clickable ProxyDog.app (output: build/ProxyDog.app)
# Release builds are universal (arm64 + x86_64); set PROXYDOG_NATIVE_ONLY=1 for a faster single-arch build.
./scripts/build_app.sh

# Build and launch
./scripts/run_app.sh
```

The first build fetches swift-nio / swift-nio-ssl via SwiftPM and compiles BoringSSL, which takes a few minutes. The analytics key is build-time configuration: copy `Support/AppConfig.plist.example` to `Support/AppConfig.plist` and fill in the Aptabase app key (gitignored); without it analytics is disabled and the UI never asks for a key.

## Usage

1. The proxy starts automatically and listens on `127.0.0.1:8888` (changeable in Settings).
2. Install the ProxyDog root certificate from the first-launch page (or Settings → Connection → SSL & certificate); otherwise HTTPS traffic only shows up as CONNECT tunnels.
3. Turn on “HTTP proxy” in Settings, or point a client at `127.0.0.1:8888` manually.
4. Verify with curl:

```bash
curl -x http://127.0.0.1:8888 http://example.com/
curl -x http://127.0.0.1:8888 https://example.com/    # add -k when the root certificate is not installed
```

Captured requests appear in the list immediately; select one to open the inspector.

## Reusing an existing proxy / VPN

If a proxy is already running (a VPN client, Clash/Surge, etc.) you do not have to turn it off: configure it as an **upstream proxy** and ProxyDog chains to it.

1. Open Settings → Connection → HTTP upstream proxy / SOCKS5 upstream proxy. Addresses are detected and pre-filled when the settings window opens (it reads the system HTTP/SOCKS proxy, e.g. `127.0.0.1:1235`); press the ↓ button to re-detect. HTTP and SOCKS5 upstreams have independent switches and are used per entry point (traffic from the HTTP proxy port uses the HTTP upstream, traffic from the SOCKS5 listener uses the SOCKS5 upstream). An empty or incomplete address simply disables that upstream.
2. Point the system proxy (or the app you are debugging) at ProxyDog: `127.0.0.1:8888`.
3. Requests are decrypted and captured by ProxyDog, then leave through the VPN proxy; the list only contains the domains the client actually visited, never the upstream proxy itself.

You can also verify on the command line (`--upstream` accepts a `socks5://` prefix):

```bash
./.build/debug/ProxyDog --headless --port 8889 --upstream socks5://127.0.0.1:1234 --out /tmp/chained.jsonl
curl -x http://127.0.0.1:8889 https://example.com/
```

Limitations: upstream proxies must support HTTP CONNECT or anonymous SOCKS5 (authenticated proxies and SOCKS5 UDP ASSOCIATE are not supported); an upstream cannot point at ProxyDog itself.

## LAN devices

To let other devices on the same Wi-Fi (a phone, tablet or another computer) use ProxyDog:

1. Settings → Connection → LAN access, turn on “Allow LAN devices” (the proxy listens on `0.0.0.0`; turning it off restores loopback-only).
2. On the device set the HTTP proxy to the displayed address, e.g. `192.168.31.37:8888`; Android proxy apps can scan the QR code.
3. The card's certificate URL `http://<LAN IP>:8888/ca` detects the device automatically: iPhone/iPad receive an installable profile; Android receives a DER certificate; HarmonyOS gets an install-instructions page with the Settings path, proxy address and download buttons (HarmonyOS cannot install a certificate by tapping the file; the page buttons save a normal file into Downloads — if the picker shows nothing, look in Files → Browse → Internal storage → Download). The certificate QR code opens the same URL. Install the certificate and trust it in the system settings (on iOS enable full trust in Certificate Trust Settings).

On HarmonyOS 4.x the installer shows “Install the CA certificate in Settings” with “provided by null”: `null` is HarmonyOS's placeholder for the calling app, not the certificate name (the certificate is `CN=ProxyDog Root CA`). Continue via Settings → Security → More security settings → Encryption and credentials → Install from storage → CA certificate and pick the downloaded file; HarmonyOS does not let a browser complete CA installation directly.
4. Device traffic appears in the request list: the client column shows a network icon, the sidebar groups it as “LAN device (IP)”, and clicking that group filters to the device.

Note: while enabled, any device on the same network can use this proxy — only enable it on trusted networks. HTTPS decryption still requires the device to trust the root certificate, and apps that pin certificates cannot be decrypted.

## Connecting SOCKS5-only apps

Some apps (Telegram, for example) only expose a SOCKS5 proxy setting. ProxyDog can open an extra SOCKS5 listener:

1. Settings → Connection → SOCKS5 proxy, turn it on (default port `8889`, changeable).
2. Configure the app with SOCKS5 proxy `127.0.0.1:8889` (leave hostname resolution to the proxy).
3. Requests show up in the list: HTTPS is decrypted automatically (`Decrypted`), plain HTTP is captured as well; non-HTTP TCP traffic (e.g. SSH) is tunnelled but not shown as a request.

```bash
./.build/debug/ProxyDog --headless --port 8888 --socks-port 8889 --out /tmp/caps.jsonl
curl --socks5-hostname 127.0.0.1:8889 https://example.com/
```

## Which app did a request come from?

A proxy only sees TCP connections, so ProxyDog resolves the local process that opened each one:

- The Overview tab shows the **client** (app name, e.g. Safari), the **process** (PID, hover for the executable path) and the **User-Agent**.
- It enumerates local TCP sockets via `libproc` and matches the client source port — no extra permissions or kernel extensions; helper processes (e.g. WebKit networking) are resolved up to their owning `.app`.
- Attribution is asynchronous: the request appears first and the app information is filled in afterwards. Long-lived browser connections are reused, so the overhead is negligible.
- ProxyDog's own traffic (analytics, update checks) is detected and hidden by default; turn it off in Settings → Connection → Ignore own requests.

![Request attribution](Docs/screenshots/en/client-app.png)

Limitations: only processes of the **current user** are visible (root daemons may show as empty); traffic forwarded from another machine/device has no local process; statically linked or socket-less edge cases may not be attributable.

## WebSocket debugging

Both `ws://` and `wss://` are supported:

1. They appear like normal requests (status 101); `wss://` is decrypted before the upgrade.
2. Select the request → Messages tab: both directions in chronological order with arrows (↑ client→server, ↓ server→client), type, time, size and a preview; select a message to see the full payload below (text with Pretty/Raw and JSON formatting, binary as hex).
3. Messages append live; oversized messages are truncated at 512 KB (marked “truncated”, byte counts stay real), and each connection keeps at most 2000 messages / 4 MB.

```bash
./.build/debug/ProxyDog --headless --port 8888 --out /tmp/caps.jsonl
./scripts/ws_test.py server 18996                                # local WS echo server
./scripts/ws_test.py plain 8888 127.0.0.1 18996                  # run ws through ProxyDog
```

Limitations: `permessage-deflate` frames are not decompressed (stored as binary), WebSocket over HTTP/2 is not supported, and ping/pong/close frames are recorded but passed through unchanged.

## Rewrite rules

The wand icon in the main toolbar opens Settings → Rules. Static rules rewrite requests and responses as they pass through the proxy, no code required; right-click a request and choose “Rewrite this URL…” to create a rule from its URL. Each rule has an optional HTTP method, a URL matcher (regex, or plain text for substring matching) and one action:

| Action | What it does | Example |
|---|---|---|
| Redirect | Forward the request to another URL | Send an endpoint to a staging environment |
| Replace request | Replace the request body with fixed content | Force fixed test parameters |
| Replace response | Answer locally without hitting upstream | Replace a live API response with local JSON |
| Modify request | Regex find/replace on the request body | Batch-change `code:0` to `code:-1` |
| Modify response | Regex find/replace on the response body | Test the frontend error path for `code:-1` |

![Rewrite settings](Docs/screenshots/en/rewrite-settings.png)

![Rule editor](Docs/screenshots/en/rewrite-editor.png)

Notes:

- Only the **first matching enabled** rule in a phase applies; disabled rules never match.
- Modify response decompresses gzip/deflate first and returns an uncompressed body with a corrected Content-Length; br/zstd, binary or bodies over 16 MB pass through untouched.
- Request body replacements/modifications support up to 32 MB; WebSocket upgrade requests are not rewritten.
- Rewritten exchanges are labelled “Rewrite · action” in the Overview tab, and HAR exports contain the rewritten content.

## Breakpoints

Unlike always-on rewrite rules, breakpoints **pause once, let you edit, and apply to a single exchange** — handy for trying values temporarily. Configure rules in Settings → Rules → Breakpoints by URL (regex/substring plus optional method) and choose the **request** or **response** phase; “Breakpoint this URL…” in the request context menu creates one quickly (request phase by default):

![Breakpoint settings](Docs/screenshots/en/breakpoint-settings.png)

When a rule hits, the main window shows a modal editor with the method, URL, status code and original body. Edit the body and press Resume, or Drop to fail the request. Multiple matches queue up (“N more waiting”):

![Breakpoint editor](Docs/screenshots/en/breakpoint-editor.png)

Notes:

- Request phase: pauses before connecting upstream, edits the request body (Content-Length fixed automatically); dropping returns 403 to the client without contacting upstream.
- Response phase: pauses before writing to the client, edits the response body (gzip/deflate is decompressed, returned uncompressed with a corrected Content-Length); dropping closes the connection.
- Only UTF-8 decodable bodies pause (binary, br/zstd and oversized bodies resume automatically); WebSocket upgrades are not paused.
- After 120 seconds without a decision the exchange resumes automatically so requests never hang.
- Breakpointed exchanges are labelled “Breakpoint · phase” in the Overview tab.

## Root certificate

> HTTPS decryption needs a trusted root certificate: while it is missing or untrusted the “SSL decryption” switch is disabled and the proxy turns decryption off automatically (HTTPS only shows as tunnels). The install entry is the “SSL & certificate” block at the bottom of Settings → Connection.

- Location: `~/Library/Application Support/ProxyDog/Certificates/ca.crt`
- Install / remove: Settings → Connection → SSL & certificate; installing adds the certificate to the login keychain with user-domain trust and triggers the standard authorization prompt. If it still shows “Not trusted”, set “ProxyDog Root CA” to “Always Trust” in Keychain Access and refresh in the app.
- The certificate is only for local debugging; remove the root certificate from Keychain Access after uninstalling the app.

## Auto-update

Auto-update is implemented in-app (the same approach as the sibling TidyMac project, no Sparkle):

1. Three seconds after launch the app fetches the manifest from `https://api.github.com/repos/welefen/ProxyDog/contents/updates/latest.json?ref=master`, falling back to `https://raw.githubusercontent.com/welefen/ProxyDog/master/updates/latest.json`.
2. The manifest contains `version`, `downloadURL`, `sha256` and `releaseNotes`; when the version is newer the ZIP is downloaded and its SHA-256 verified.
3. The archive is extracted; the bundle identifier (`com.proxydog.app`) and version are verified, and the new `ProxyDog.app` is staged. “Install and restart” swaps it in after the app quits and relaunches it.
4. When an update is available the version label in the main-window sidebar is replaced by a circular update button: a pulsing down arrow while downloading, then an up arrow once ready. Hovering expands it into a “Finish update” pill; clicking installs and restarts (same interaction as TidyMac).
5. Automatic checks only run for installed builds (development builds under `build/` opt out). Debug overrides: `PROXYDOG_UPDATE_FEED`, `PROXYDOG_CURRENT_VERSION`, `PROXYDOG_UPDATE_TOKEN`, and `PROXYDOG_UPDATE_DEBUG=1` (log to `/tmp/proxydog-update-debug.log`).

Publishing a release:

```bash
# 1. Bump CFBundleShortVersionString in Support/Info.plist
# 2. Build dist/ artifacts and write updates/ProxyDog-<version>.zip + updates/latest.json
./scripts/publish_update.sh
# 3. Commit and push (or ./scripts/publish_update.sh --push to commit and tag)
git add updates scripts && git commit -m "release: ProxyDog <version>" && git push origin master
```

`package.sh` only packages (DMG + ZIP + SHA256SUMS in `dist/`); `publish_update.sh` additionally refreshes the `updates/` feed. The repository must be public so clients can download releases.

> Regular commits must **not** run `publish_update.sh` and must not touch the zip/dmg/manifest under `updates/`; only refresh those artifacts when actually cutting a release (and tag it).

## Analytics

Analytics uses Aptabase. The app key is configured once **at development/build time**: `AptabaseAppKey` in `Support/AppConfig.plist` is injected into the app bundle's `Info.plist` by `scripts/build_app.sh`, so there is no key field in the settings or onboarding UI. The file is not committed; without it analytics is fully disabled.

Events contain only behaviours such as launch, start/stop proxy and export, plus basic OS version information — never request content — which is why there is no privacy page. For debugging, override with `PROXYDOG_APTABASE_KEY` or `--aptabase-key`.

## Project structure

```
Sources/ProxyDog/
├── ProxyDogApp.swift        # SwiftUI entry point, windows, menus
├── AppState.swift           # App state and actions (single data entry for the UI)
├── main.swift               # normal launch / --headless split
├── Models/                  # Capture models, stores, settings, build-time config, HAR, analytics
├── Core/                    # NIO proxy engine, certificate authority, system proxy
├── UI/                      # Main window, settings, onboarding, design system
└── Dev/                     # Headless runner and self-tests
scripts/                     # Build, run, test, screenshot, icon and demo-traffic scripts
Support/                     # Info.plist, app icon, AppConfig.plist(.example)
```

## Development and testing

```bash
# Fast compile check
./scripts/build.sh

# End-to-end proxy tests: plain HTTP, HTTPS decryption, POST, failures, capture assertions, port reuse
./scripts/test_proxy.sh

# Upstream proxy (chaining) tests: bundled dual-protocol proxy (HTTP CONNECT + SOCKS5)
./scripts/test_upstream.sh
UPSTREAM_REAL=127.0.0.1:1235 ./scripts/test_upstream.sh   # also run against a real VPN HTTP proxy

# HTTP/2 tests: ALPN h2, h2 capture assertions, HTTP/1.1 fallback
./scripts/test_http2.sh

# Rewrite rule tests: all five actions, disabled rules, capture annotations
./scripts/test_rewrite.sh

# Breakpoint tests: pause on request/response, body edits, drops, disabled rules, capture phases
./scripts/test_breakpoint.sh

# Attribution tests: curl / Python clients / MITM / SOCKS5 connections all resolve an app
./scripts/test_attribution.sh

# WebSocket tests: ws/wss handshake, MITM, both directions, fragmentation, 1MB truncation
./scripts/test_websocket.sh

# SOCKS5 listener tests: HTTPS decryption, HTTP capture, SOCKS5 upstream chaining, failures
./scripts/test_socks.sh
UPSTREAM_SOCKS_REAL=socks5://127.0.0.1:1234 ./scripts/test_socks.sh   # also run against a real VPN SOCKS5 port

# Headless self-test: certificate issuance, HAR/cURL export, in-process restart, port conflicts, settings persistence
./.build/debug/ProxyDog --headless --selftest

# Headless proxy (JSON Lines capture events)
./.build/debug/ProxyDog --headless --port 8899 --out /tmp/captures.jsonl

# Localization completeness
python3 scripts/check_localization.py

# Package / publish an update (writes dist/ and updates/latest.json)
./scripts/package.sh
./scripts/publish_update.sh

# Demo traffic / reset app state / capture a window
./scripts/demo_traffic.sh
./scripts/reset_app.sh
./scripts/screenshot.sh /tmp/proxydog.png
```

For UI work without real traffic, load sample data (`--sample-tab body` opens the Body tab, `--sample-request N` selects the Nth row). For load testing, `--sample-stress N` loads N synthetic requests (temporarily lifts the 2000-record cap and prints load/filter/layout timing and memory usage to stderr):

```bash
defaults write com.proxydog.app app.onboardingCompleted -bool true
./build/ProxyDog.app/Contents/MacOS/ProxyDog --sample-traffic
./build/ProxyDog.app/Contents/MacOS/ProxyDog --sample-traffic --sample-tab body
./build/ProxyDog.app/Contents/MacOS/ProxyDog --sample-traffic --sample-stress 10000
```

## Known limitations

- HTTP/2 is client-side only: ProxyDog negotiates HTTP/2 with browsers and captures per stream, but upstream connections stay HTTP/1.1 (no end-to-end h2→h2), and Server Push, h2 extended CONNECT / WebSocket, trailers and 1xx responses are not shown. MITM on the SOCKS5 listener remains HTTP/1.1.
- HTTP/3 (QUIC) is not captured: QUIC runs over UDP while the macOS HTTP/HTTPS system proxy only forwards TCP, so browsers fall back to h2/h1 when proxied and payloads are still complete; genuinely QUIC-only traffic bypasses ProxyDog. Intercepting QUIC would require system-level UDP interception (Network Extension / System Extension with signing entitlements) plus a full QUIC + HTTP/3 stack, which is outside the scope of a plain app. When a response carries `Alt-Svc: h3` the inspector notes that the site supports HTTP/3 (a hint only; QUIC traffic is still not capturable).
- Upstream TLS certificates are not validated, to make self-signed development servers usable.
- WebSocket does not decompress `permessage-deflate` frames and does not support WebSocket over HTTP/2 (h2 extended CONNECT fails and is explained in the inspector).
- At most 2 MB per request/response body is stored (the rest is still forwarded, just not recorded).
- Turning off the system proxy simply disables it; the previous proxy configuration is not restored.

## Version

v1.0.3

- Universal binary: the same download now runs natively on Apple Silicon and Intel Macs.
- Release artifacts are built for both architectures; no other changes.

v1.0.2

- Proxy environment injection: with the system proxy on, apps launched afterwards receive HTTP_PROXY / HTTPS_PROXY / ALL_PROXY and NODE_EXTRA_CA_CERTS, plus a login LaunchAgent; on by default and cleaned up on quit.
- The app no longer changes the system proxy automatically at launch, avoiding unnecessary authorization prompts.
- YAML responses render as text; cookie tables scroll horizontally; the request/response body split is draggable.
- AI analysis polish: dedicated prompt card, request-count input, uploaded-image and form-value options, more providers and API-key shortcuts.
- Documentation and screenshots refreshed.

v1.0.1

- New AI analysis: configurable model providers (OpenAI / DeepSeek / Doubao / Kimi / Qwen / Zhipu / SiliconFlow / OpenRouter / Anthropic / Gemini / custom), editable prompt, request count, uploaded images and form values.
- HAR import, dedicated cookie tables, File and Error filters, multipart file previews.
- Draggable request/response body split, upstream proxy tied to the system proxy.

v1.0.0
