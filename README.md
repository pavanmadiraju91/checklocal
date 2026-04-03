# checklocal

**See every server running on your machine — instantly.**

A single HTML file that auto-discovers all HTTP servers on localhost, shows live thumbnail previews, and lets you kill any server with one click.

![checklocal](https://img.shields.io/badge/zero%20dependencies-just%20HTML-00ff87?style=flat-square)

## Quick Start

```bash
curl -fsSL https://raw.githubusercontent.com/pavanmadiraju91/checklocal/main/install.sh | bash
```

This downloads one HTML file, detects what's on your system (python3, node, php, or ruby), starts a local server, and opens your browser. That's it.

### Manual install

```bash
# Download
curl -O https://raw.githubusercontent.com/pavanmadiraju91/checklocal/main/app.html

# Serve (pick whichever you have)
python3 -m http.server 9999
# or: npx serve . -l 9999
# or: php -S localhost:9999
# or: ruby -run -e httpd . -p 9999

# Open
open http://localhost:9999/app.html
```

## How It Works

1. **Scans labeled ports first** (React 3000, Vite 5173, Django 8000, etc.) for instant results
2. **Sweeps the full range** (1024–10000 by default) in batches to discover anything else
3. **Shows live thumbnails** via scaled iframes for each detected server
4. **Detects its own server** so you always see checklocal itself in the list

### Port Detection

Uses `<img>` tag timing — open ports respond to favicon requests in ~2–30ms on loopback, while closed ports stall for 200ms+. No CORS issues, no backend needed. A secondary `fetch` with `mode: 'no-cors'` confirms HTTP services and filters out raw TCP (databases, etc.).

### Kill a Server

Click the **&#x25A0;** button on any card. The kill command is copied to your clipboard:

- **macOS**: `lsof -ti:PORT | xargs kill -9`
- **Linux**: `fuser -k PORT/tcp`

A toast notification appears — just paste in your terminal.

## Keyboard Shortcuts

| Key | Action |
|-----|--------|
| `R` | Rescan all ports |
| `C` | Open/close configuration panel |

## Configuration

Click **Configure** or press `C` to adjust:

- **Scan range** — start/end ports (default 1024–10000)
- **Batch size** — ports scanned in parallel per batch (default 30)
- **Port labels** — add/edit/remove framework hints for any port

Settings are saved in `localStorage` and override `config.json`. Drop a `config.json` next to `index.html` to set team-wide defaults:

```json
{
  "scanRange": { "start": 1024, "end": 10000 },
  "batchSize": 30,
  "portHints": {
    "3000": "React / Next.js",
    "8080": "Spring Boot / Vue"
  }
}
```

## Requirements

- A modern browser (Chrome, Firefox, Edge, Safari)
- Must be served over `http://` — won't work from `file://` or `https://` (mixed content blocks localhost probes)
- Any static file server works: `python3 -m http.server`, `npx serve`, `php -S localhost:9999`, etc.

## License

MIT
