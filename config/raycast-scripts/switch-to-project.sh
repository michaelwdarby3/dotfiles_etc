#!/bin/bash
# @raycast.schemaVersion 1
# @raycast.title Switch to SFC Project
# @raycast.mode silent
# @raycast.packageName SFC
# @raycast.icon 📂
# @raycast.argument1 { "type": "text", "placeholder": "1-5" }
# @raycast.description Open iTerm2 + zellij for ~/sfc/project_<N>.

set -euo pipefail
N="${1:?need project number}"

osascript <<APPLESCRIPT
tell application "iTerm2"
  activate
  if (count of windows) = 0 then
    create window with default profile
  else
    tell current window to create tab with default profile
  end if
  tell current session of current window
    write text "proj $N"
  end tell
end tell
APPLESCRIPT
