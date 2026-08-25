# God's Eye View — install on your PC

Setup helpers for [bilawalsidhu/gods-eye-view](https://github.com/bilawalsidhu/gods-eye-view),
a photorealistic 3D globe with live aircraft, ships, satellites, earthquakes and public
cameras, driven by public data feeds.

These scripts install it end to end: correct Node version, clone, dependencies, `.env`.

---

## Quick start

### macOS / Linux

```bash
bash setup.sh
```

Or install somewhere specific:

```bash
bash setup.sh ~/projects
```

### Windows

Open PowerShell and run:

```powershell
powershell -ExecutionPolicy Bypass -File setup.ps1
```

Or:

```powershell
powershell -ExecutionPolicy Bypass -File setup.ps1 -ParentDir C:\projects
```

The script will pause once and ask for your Google Maps API key — paste it, or press
Enter to skip and add it to `.env` later.

---

## Then run it

```bash
cd gods-eye-view
npm run dev -- --host localhost --port 4173
```

Open **http://localhost:4173**.

A first-run card offers to stage a mission for you — Live Contacts, Space Missions,
Environmental — or you can explore manually.

**Keyboard:** `1`–`7` visual styles (CRT, NVG, FLIR…) · `H` HUD · `D` detection overlay ·
`C` cockpit · `Esc` out.

---

## What the scripts do

1. **Check Node.** The project requires **Node 24.14+ (or 26.x)** — enforced by its
   `package.json`. If your Node is older or missing, the script installs a supported
   version (nvm on macOS/Linux, winget on Windows).
2. **Clone** the repo into `gods-eye-view/`. If it's already there, it pulls instead.
3. **`npm install`** — about 200 packages, roughly a minute.
4. **Create `.env`** from `.env.example` and optionally write your Google Maps key in.

Re-running is safe: an existing `.env` is never overwritten.

---

## API keys

Only **one** key is actually required. Everything else is optional, and most of the
globe works with no keys at all.

### Required

| Key | What it buys | Where |
|-----|--------------|-------|
| `GOOGLE_MAPS_API_KEY` | The photorealistic 3D planet | [Google Cloud Console](https://console.cloud.google.com/) |

Enable the **Map Tiles API** on your Google Cloud project. It's metered billing, so
**set a budget alert** (Billing → Budgets & alerts) and restrict the key by HTTP
referrer before you use it much.

Without this key the app still boots — you just don't get the 3D globe.

### Free with no keys at all

Flights (anonymous OpenSky), military traffic, satellites, earthquakes, CCTV, radio,
bikeshare, space missions, and every bundled dataset.

### Optional extras

| Key | What it adds | Cost |
|-----|--------------|------|
| `OPENAI_API_KEY` | Voice control + AI HUD summary | metered |
| `AISSTREAM_API_KEY` | Live global ship positions | free signup |
| `FIRMS_MAP_KEY` | Live wildfire detections (NASA) | free |
| `TOMTOM_API_KEY` | Real traffic instead of the built-in simulation | free tier |
| `CESIUM_ION_TOKEN` | Bing imagery stacks + world terrain | free tier |
| `OPENSKY_CLIENT_ID` / `_SECRET` | More flight-polling credits | free |

All of them go in `.env`. Restart the dev server after editing it.

> `GOOGLE_MAPS_API_KEY` and `CESIUM_ION_TOKEN` are sent to the browser by design and are
> visible in devtools — restrict them at the provider rather than trying to hide them.
> Every other key stays server-side.

---

## Verified working

This exact sequence was run and checked before handing it over:

- `npm install` — 201 packages, clean
- `npm test` — full unit suite passing
- `npm run build` — production build succeeds
- `npm run dev` — server up on :4173, app boots in Chromium with the first-run card,
  HUD and dock rendering

Verified on Node 24.19.0 / npm 11.17.0, Linux x64.

---

## Troubleshooting

**`Unsupported engine` / `EBADENGINE` on install**
Your Node is too old. Check with `node -v` — you need 24.14+ or 26.x. On macOS/Linux:
`nvm install 24 && nvm use 24`. On Windows, re-run `setup.ps1` in a *fresh* PowerShell
window (winget only updates PATH for new shells).

**Port 4173 already in use**
Pick another: `npm run dev -- --host localhost --port 5173`.

**Globe is black / no terrain**
`GOOGLE_MAPS_API_KEY` is missing or the Map Tiles API isn't enabled on that Google Cloud
project. Check `.env`, then restart the dev server.

**Mic button says voice unavailable**
That's expected without `OPENAI_API_KEY`. Everything else still works.

**`npm install` warns about install scripts**
Newer npm gates postinstall scripts. If the build misbehaves, run
`npm approve-scripts --allow-scripts-pending` and re-install.

**Sharing on your network**
It binds to localhost on purpose — the dev server brokers your API keys, so anyone who
can reach it can spend your quota. Only use `--host 0.0.0.0` on a network you trust, and
set provider-side budget caps first. See the project's `SECURITY.md`.

---

## Upstream docs

- [README](https://github.com/bilawalsidhu/gods-eye-view#readme) — full feature tour
- [DATA_SOURCES.md](https://github.com/bilawalsidhu/gods-eye-view/blob/main/DATA_SOURCES.md) — every feed and its provenance
- [SECURITY.md](https://github.com/bilawalsidhu/gods-eye-view/blob/main/SECURITY.md) — key handling and threat model
- [TESTING.md](https://github.com/bilawalsidhu/gods-eye-view/blob/main/TESTING.md) — the QA harness

MIT licensed, by Bilawal Sidhu.
