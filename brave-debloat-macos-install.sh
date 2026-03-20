#!/bin/bash
#
# Brave Debloat installer for macOS
# Reads policies from policies.json (single source of truth) and applies them.
#
# Usage:
#   sudo ./brave-debloat-macos-install.sh          # System-wide (mandatory, requires admin)
#   ./brave-debloat-macos-install.sh --user         # Current user only (recommended level, no admin)
#
set -euo pipefail

# --- Resolve policies.json relative to the script location ---
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
POLICIES_JSON="$SCRIPT_DIR/policies.json"

if [ ! -f "$POLICIES_JSON" ]; then
    echo "Error: policies.json not found at $POLICIES_JSON"
    echo "Make sure policies.json is in the same directory as this script."
    exit 1
fi

# --- Parse arguments ---
USER_MODE=false
if [ "${1:-}" = "--user" ]; then
    USER_MODE=true
fi

echo "Starting Brave Debloat installer for macOS"

if [ "$USER_MODE" = true ]; then
    echo "Mode: user (recommended-level policies, no admin required)"
    echo ""
    echo "Note: User-level policies are set as 'recommended' defaults."
    echo "They can be overridden in Brave settings. For mandatory (locked)"
    echo "policies, run without --user: sudo ./brave-debloat-macos-install.sh"
    echo ""

    # Validate JSON before applying
    echo "Validating policies.json..."
    if ! python3 -m json.tool "$POLICIES_JSON" > /dev/null; then
        echo "Error: policies.json is not valid JSON"
        exit 1
    fi

    # User mode: use 'defaults write' to set each policy individually
    # This writes to ~/Library/Preferences/com.brave.Browser.plist
    echo "Applying policies from policies.json via 'defaults write'..."

    python3 - "$POLICIES_JSON" <<'PYTHON_SCRIPT'
import json, subprocess, sys

policies_path = sys.argv[1]
with open(policies_path) as f:
    policies = json.load(f)

for key, value in policies.items():
    if isinstance(value, bool):
        flag = '-bool'
        val = 'TRUE' if value else 'FALSE'
    elif isinstance(value, int):
        flag = '-integer'
        val = str(value)
    elif isinstance(value, str):
        flag = '-string'
        val = value
    else:
        print(f'  Skipping {key}: unsupported type {type(value).__name__}')
        continue

    result = subprocess.run(
        ['defaults', 'write', 'com.brave.Browser', key, flag, val],
        capture_output=True, text=True
    )
    if result.returncode == 0:
        print(f'  Set {key} = {value}')
    else:
        print(f'  FAILED {key}: {result.stderr.strip()}', file=sys.stderr)
PYTHON_SCRIPT

    PLIST_FILE="$HOME/Library/Preferences/com.brave.Browser.plist"
    echo ""
    echo "Brave Debloat installed successfully!"
    echo ""
    echo "Policies are stored in: $PLIST_FILE"
    echo "Level: Recommended (user can override in Brave settings)"

else
    # System mode: convert JSON to plist and install to managed preferences
    echo "Mode: system-wide (mandatory policies, requires admin)"
    echo ""

    # Validate JSON before system write
    echo "Validating policies.json..."
    if ! python3 -m json.tool "$POLICIES_JSON" > /dev/null; then
        echo "Error: policies.json is not valid JSON"
        exit 1
    fi

    PLIST_FILE="/Library/Managed Preferences/com.brave.Browser.plist"

    # Create managed preferences directory if needed
    sudo mkdir -p "/Library/Managed Preferences"
    sudo chown root:wheel "/Library/Managed Preferences"
    sudo chmod 755 "/Library/Managed Preferences"

    # Backup existing plist if present
    if [ -f "$PLIST_FILE" ]; then
        echo "Backing up existing plist to ${PLIST_FILE}.backup"
        sudo cp "$PLIST_FILE" "${PLIST_FILE}.backup"
    fi

    # Convert JSON -> plist using plutil (built into macOS)
    echo "Converting policies.json to plist format..."
    sudo cp "$POLICIES_JSON" "$PLIST_FILE"
    sudo plutil -convert xml1 "$PLIST_FILE"
    sudo chown root:wheel "$PLIST_FILE"
    sudo chmod 644 "$PLIST_FILE"

    # Restart cfprefsd to pick up managed preference changes
    echo "Restarting preferences daemon..."
    sudo killall cfprefsd 2>/dev/null || true

    echo ""
    echo "Brave Debloat installed successfully!"
    echo ""
    echo "Policies are stored in: $PLIST_FILE"
    echo "Level: Mandatory (user cannot override in Brave settings)"
fi

echo ""
echo "IMPORTANT: Please completely quit and restart Brave for changes to take effect."
echo "  (Use Cmd+Q or Brave menu > Quit Brave - don't just close windows)"
echo ""
echo "To verify: open Brave and visit brave://policy"
