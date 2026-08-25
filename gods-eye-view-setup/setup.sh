#!/usr/bin/env bash
# God's Eye View — one-shot installer for macOS / Linux.
#
#   bash setup.sh              # install into ./gods-eye-view
#   bash setup.sh ~/projects   # install into ~/projects/gods-eye-view
#
# Installs Node 24 via nvm if your Node is too old, clones the repo,
# installs dependencies, and creates .env. Safe to re-run.

set -euo pipefail

REPO_URL="https://github.com/bilawalsidhu/gods-eye-view.git"
PARENT_DIR="${1:-$PWD}"
TARGET_DIR="$PARENT_DIR/gods-eye-view"
NODE_MAJOR=24

bold()  { printf '\033[1m%s\033[0m\n' "$*"; }
info()  { printf '\033[36m==>\033[0m %s\n' "$*"; }
ok()    { printf '\033[32m ok\033[0m %s\n' "$*"; }
warn()  { printf '\033[33m  !\033[0m %s\n' "$*"; }
die()   { printf '\033[31mERROR\033[0m %s\n' "$*" >&2; exit 1; }

bold "God's Eye View — setup"
echo

# ---------------------------------------------------------------- prereqs ---
command -v git >/dev/null 2>&1 || die "git is not installed. Install it, then re-run.
  macOS:  xcode-select --install
  Ubuntu: sudo apt install git"

# ------------------------------------------------------------------- node ---
# The project requires Node >=24.14.0 <25, or >=26 <27.
node_ok() {
  command -v node >/dev/null 2>&1 || return 1
  node -e 'const [a,b]=process.versions.node.split(".").map(Number);
           process.exit(((a===24&&b>=14)||a===26)?0:1)' 2>/dev/null
}

if node_ok; then
  ok "Node $(node -v) meets the requirement."
else
  if command -v node >/dev/null 2>&1; then
    warn "Node $(node -v) is not supported (need 24.14+ or 26.x)."
  else
    warn "Node is not installed."
  fi

  export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  if [ ! -s "$NVM_DIR/nvm.sh" ]; then
    info "Installing nvm (Node version manager)…"
    curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
  fi
  # shellcheck disable=SC1091
  . "$NVM_DIR/nvm.sh"

  info "Installing Node ${NODE_MAJOR}…"
  nvm install "$NODE_MAJOR"
  nvm use "$NODE_MAJOR"
  nvm alias default "$NODE_MAJOR" >/dev/null

  node_ok || die "Node $(node -v) still doesn't meet the requirement."
  ok "Node $(node -v) installed."
fi

# ------------------------------------------------------------------ clone ---
if [ -d "$TARGET_DIR/.git" ]; then
  info "Repo already present at $TARGET_DIR — pulling latest…"
  git -C "$TARGET_DIR" pull --ff-only || warn "Pull skipped (local changes?). Continuing."
else
  info "Cloning into $TARGET_DIR…"
  mkdir -p "$PARENT_DIR"
  git clone "$REPO_URL" "$TARGET_DIR"
fi
cd "$TARGET_DIR"

# --------------------------------------------------------------- install ---
info "Installing dependencies (this takes a minute)…"
npm install
ok "Dependencies installed."

# ------------------------------------------------------------------- env ---
if [ -f .env ]; then
  ok ".env already exists — leaving it alone."
else
  cp .env.example .env
  ok "Created .env from .env.example"
fi

# Offer to write the one required key straight into .env.
if grep -q '^GOOGLE_MAPS_API_KEY=your_google_maps_api_key_here' .env 2>/dev/null; then
  echo
  bold "Google Maps API key"
  echo "This is the one key the app needs — it buys the photorealistic 3D globe."
  echo "Get one at https://console.cloud.google.com/  (enable 'Map Tiles API')."
  echo "Press Enter to skip and paste it into .env yourself later."
  printf 'Paste your key: '
  read -r GMAPS_KEY || GMAPS_KEY=""
  if [ -n "${GMAPS_KEY:-}" ]; then
    # Use a temp file so this works identically on BSD and GNU sed.
    sed "s|^GOOGLE_MAPS_API_KEY=.*|GOOGLE_MAPS_API_KEY=${GMAPS_KEY}|" .env > .env.tmp \
      && mv .env.tmp .env
    ok "Key written to .env"
  else
    warn "Skipped. Edit .env and set GOOGLE_MAPS_API_KEY before the globe will load."
  fi
fi

# ----------------------------------------------------------------- finish ---
echo
bold "Done. Start it with:"
echo
echo "  cd \"$TARGET_DIR\""
echo "  npm run dev -- --host localhost --port 4173"
echo
echo "Then open http://localhost:4173"
echo
echo "Optional keys (all in .env, all free unless noted):"
echo "  OPENAI_API_KEY   voice control + AI HUD summary (metered)"
echo "  CESIUM_ION_TOKEN extra imagery + world terrain"
echo "  FIRMS_MAP_KEY    live wildfire detections (NASA, free)"
echo "  TOMTOM_API_KEY   real traffic instead of the simulation (free tier)"
echo "  AISSTREAM_API_KEY live ship positions (free)"
