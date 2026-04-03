#!/usr/bin/env bash
set -e

# checklocal installer
# Downloads the app and starts a local server using whatever is available.

PORT=9999
DIR="$HOME/.checklocal"
APP="$DIR/app.html"
CONFIG="$DIR/config.json"
BASE_URL="https://raw.githubusercontent.com/pavanmadiraju91/checklocal/main"

# Colors
GREEN='\033[0;32m'
DIM='\033[0;90m'
BOLD='\033[1m'
RESET='\033[0m'

info() { echo -e "${GREEN}▸${RESET} $1"; }
dim()  { echo -e "${DIM}  $1${RESET}"; }

echo ""
echo -e "${BOLD}checklocal${RESET} — see every server on your machine"
echo ""

# ─── Download ──────────────────────────────────────────────────────────────
info "Downloading to $DIR"
mkdir -p "$DIR"
curl -fsSL "$BASE_URL/app.html" -o "$APP"
curl -fsSL "$BASE_URL/config.json" -o "$CONFIG" 2>/dev/null || true
dim "done"

# ─── Find a server ─────────────────────────────────────────────────────────
SERVER_CMD=""
SERVER_NAME=""

if command -v python3 &>/dev/null; then
  SERVER_CMD="python3 -m http.server $PORT -d $DIR"
  SERVER_NAME="python3"
elif command -v python &>/dev/null; then
  # Check if it's Python 2 or 3
  PY_VER=$(python -c 'import sys; print(sys.version_info[0])' 2>/dev/null || echo "2")
  if [ "$PY_VER" = "3" ]; then
    SERVER_CMD="python -m http.server $PORT -d $DIR"
    SERVER_NAME="python"
  else
    SERVER_CMD="cd $DIR && python -m SimpleHTTPServer $PORT"
    SERVER_NAME="python2"
  fi
elif command -v npx &>/dev/null; then
  SERVER_CMD="npx -y serve $DIR -l $PORT -s --no-clipboard"
  SERVER_NAME="npx serve"
elif command -v php &>/dev/null; then
  SERVER_CMD="php -S 127.0.0.1:$PORT -t $DIR"
  SERVER_NAME="php"
elif command -v ruby &>/dev/null; then
  SERVER_CMD="ruby -run -e httpd $DIR -p $PORT"
  SERVER_NAME="ruby"
elif command -v busybox &>/dev/null && busybox --list 2>/dev/null | grep -q httpd; then
  SERVER_CMD="busybox httpd -f -p $PORT -h $DIR"
  SERVER_NAME="busybox"
fi

if [ -z "$SERVER_CMD" ]; then
  echo ""
  echo -e "${BOLD}No HTTP server found.${RESET}"
  echo ""
  echo "checklocal needs any one of: python3, node/npx, php, or ruby."
  echo "If you don't have any of these, you probably don't need checklocal yet —"
  echo "it's for developers who have local servers running."
  echo ""
  echo "To install one:"
  echo "  brew install python3       # macOS"
  echo "  sudo apt install python3   # Ubuntu/Debian"
  echo "  npm install -g serve       # if you have Node.js"
  echo ""
  exit 1
fi

# ─── Check if port is free ─────────────────────────────────────────────────
if command -v lsof &>/dev/null && lsof -i ":$PORT" &>/dev/null; then
  info "Port $PORT is in use, finding a free one..."
  for p in 9998 9997 9996 9995 8999 8998; do
    if ! lsof -i ":$p" &>/dev/null; then
      PORT=$p
      # Re-build the server command with the new port
      case "$SERVER_NAME" in
        python3)   SERVER_CMD="python3 -m http.server $PORT -d $DIR" ;;
        python)    SERVER_CMD="python -m http.server $PORT -d $DIR" ;;
        python2)   SERVER_CMD="cd $DIR && python -m SimpleHTTPServer $PORT" ;;
        "npx serve") SERVER_CMD="npx -y serve $DIR -l $PORT -s --no-clipboard" ;;
        php)       SERVER_CMD="php -S 127.0.0.1:$PORT -t $DIR" ;;
        ruby)      SERVER_CMD="ruby -run -e httpd $DIR -p $PORT" ;;
        busybox)   SERVER_CMD="busybox httpd -f -p $PORT -h $DIR" ;;
      esac
      break
    fi
  done
fi

URL="http://localhost:$PORT/app.html"

# ─── Start server ──────────────────────────────────────────────────────────
info "Starting server on port $PORT (using $SERVER_NAME)"
dim "$SERVER_CMD"
$SERVER_CMD &>/dev/null &
SERVER_PID=$!

# Wait a moment for the server to start
sleep 0.5

# Verify it started
if ! kill -0 $SERVER_PID 2>/dev/null; then
  echo "Failed to start server. Try manually:"
  echo "  cd $DIR && python3 -m http.server $PORT"
  exit 1
fi

# ─── Open browser ──────────────────────────────────────────────────────────
info "Opening $URL"
echo ""

if command -v open &>/dev/null; then
  open "$URL"
elif command -v xdg-open &>/dev/null; then
  xdg-open "$URL"
elif command -v wslview &>/dev/null; then
  wslview "$URL"
else
  echo "Open this in your browser: $URL"
fi

echo -e "${BOLD}Server running.${RESET} Press Ctrl+C to stop."
echo ""

# ─── Cleanup on exit ───────────────────────────────────────────────────────
trap "kill $SERVER_PID 2>/dev/null; echo ''; info 'Server stopped.'; exit 0" INT TERM
wait $SERVER_PID
