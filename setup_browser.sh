#!/usr/bin/env bash
# نصب مرورگر و کتابخانه‌هایش بدون دسترسی مدیر
set -e
ROOT="$PWD"
APT="$ROOT/.apt"
export TMPDIR="$ROOT/.tmp"
rm -rf "$APT" "$ROOT/libs" "$TMPDIR"
mkdir -p "$APT/lists/partial" "$APT/cache/archives/partial" "$ROOT/libs" "$TMPDIR"

OPTS=(-o Dir::State::Lists="$APT/lists" -o Dir::Cache="$APT/cache" -o Debug::NoLocking=1 -o APT::Sandbox::User=)
apt-get "${OPTS[@]}" update

PKGS=()
for p in libnspr4 libnss3 libatk1.0-0 libatk-bridge2.0-0 libatspi2.0-0 libcups2 libdbus-1-3 \
         libdrm2 libgbm1 libglib2.0-0 libpango-1.0-0 libcairo2 libasound2 libx11-6 libxcb1 \
         libxcomposite1 libxdamage1 libxext6 libxfixes3 libxkbcommon0 libxrandr2 libexpat1; do
  if apt-cache "${OPTS[@]}" show "${p}t64" >/dev/null 2>&1; then PKGS+=("${p}t64"); else PKGS+=("$p"); fi
done

apt-get "${OPTS[@]}" install -y -d --no-install-recommends "${PKGS[@]}"
for deb in "$APT"/cache/archives/*.deb; do dpkg -x "$deb" "$ROOT/libs"; done
rm -rf "$APT"

python -m playwright install --only-shell chromium
rm -rf "$TMPDIR"

export LD_LIBRARY_PATH="$ROOT/libs/usr/lib/x86_64-linux-gnu:$ROOT/libs/lib/x86_64-linux-gnu"
BIN=$(find "$HOME/.cache/ms-playwright" -type f -name chrome-headless-shell | head -n1)
echo "بررسی کتابخانه‌های کم:"
if ldd "$BIN" | grep "not found"; then exit 1; fi
echo "مرورگر آماده است"
