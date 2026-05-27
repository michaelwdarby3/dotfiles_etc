#!/bin/bash
# @raycast.schemaVersion 1
# @raycast.title Open Discord Channel for Current Project
# @raycast.mode silent
# @raycast.packageName SFC
# @raycast.icon 💬
# @raycast.description Reads the project number from the frontmost iTerm2 tab title (P<N>) and opens Discord to that channel.

set -euo pipefail

title="$(osascript -e 'tell application "iTerm2" to tell current session of current window to get name' 2>/dev/null || true)"
num="$(printf '%s' "$title" | grep -oE 'P[1-9]' | head -1 | tr -d P || true)"
if [ -z "$num" ]; then
  echo "Couldn't detect project number from iTerm2 tab title (expected 'P<N>')."
  exit 1
fi

# Configure DISCORD_GUILD_ID + per-project channel IDs in ~/.config/sfc-discord.env
# (gitignored; lookup table from project number to Discord channel ID).
config="$HOME/.config/sfc-discord.env"
if [ ! -f "$config" ]; then
  cat >&2 <<EOF
No ~/.config/sfc-discord.env found. Create one like:

  DISCORD_GUILD_ID=123456789012345678
  DISCORD_CHANNEL_1=111111111111111111
  DISCORD_CHANNEL_2=222222222222222222
  ...

Channel IDs come from Discord → right-click channel → Copy Channel ID (with Developer Mode on).
EOF
  exit 1
fi
# shellcheck disable=SC1090
source "$config"

guild="${DISCORD_GUILD_ID:-}"
chan_var="DISCORD_CHANNEL_$num"
chan="${!chan_var:-}"
if [ -z "$guild" ] || [ -z "$chan" ]; then
  echo "Missing DISCORD_GUILD_ID or $chan_var in $config"
  exit 1
fi

open "discord://discord.com/channels/$guild/$chan"
