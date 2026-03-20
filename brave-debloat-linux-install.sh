#!/bin/bash
#
# Brave Debloat installer for Linux
# Reads policies from policies.json (single source of truth) and applies them.
#
# Usage:
#   sudo ./brave-debloat-linux-install.sh                # Mandatory policies (user cannot override)
#   sudo ./brave-debloat-linux-install.sh --recommended   # Recommended policies (user can override)
#
# Note: Linux requires root/sudo for both modes. Chromium on Linux does not
# support user-level policy directories.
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

# --- Check for root ---
if [ "$EUID" -ne 0 ]; then
    echo "Error: This script must be run with sudo."
    echo "Linux does not support user-level browser policies."
    echo ""
    echo "Usage:"
    echo "  sudo \"$0\"               # Mandatory policies"
    echo "  sudo \"$0\" --recommended  # Recommended policies (user can override)"
    exit 1
fi

# --- Parse arguments ---
POLICY_DIR="/etc/brave/policies/managed"
LEVEL="mandatory"

if [ "${1:-}" = "--recommended" ]; then
    POLICY_DIR="/etc/brave/policies/recommended"
    LEVEL="recommended"
fi

echo "Starting Brave Debloat installer for Linux"
echo "Mode: $LEVEL"
echo ""

# Validate JSON before system write
echo "Validating policies.json..."
if ! python3 -m json.tool "$POLICIES_JSON" > /dev/null; then
    echo "Error: policies.json is not valid JSON"
    exit 1
fi

# Create policy directory
mkdir -p "$POLICY_DIR"

# Copy the policies file
cp "$POLICIES_JSON" "$POLICY_DIR/policies.json"
chmod 644 "$POLICY_DIR/policies.json"

echo "Brave Debloat installed successfully!"
echo ""
echo "Policies are stored in: $POLICY_DIR/policies.json"
if [ "$LEVEL" = "mandatory" ]; then
    echo "Level: Mandatory (user cannot override in Brave settings)"
else
    echo "Level: Recommended (user can override in Brave settings)"
fi
echo ""
echo "Restart Brave and visit brave://policy to verify."
