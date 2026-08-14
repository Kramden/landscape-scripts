#!/bin/bash
# Description: Retrieves battery health, current charge status, and capacity for remote diagnostics.

echo "=== BATTERY HEALTH REPORT ==="

# Make sure upower itself is available and working before trusting an empty result
if ! command -v upower &> /dev/null; then
    echo "RESULT: UNKNOWN - upower is not installed on this machine."
    echo "Note: Battery presence could not be determined; the diagnostic tool itself is missing."
    exit 1
fi

if ! UPOWER_LIST=$(upower -e 2>&1); then
    echo "RESULT: UNKNOWN - upower failed to respond."
    echo "Note: The upower/UPower service may be unavailable; this is not a hardware finding."
    echo "Details: $UPOWER_LIST"
    exit 1
fi

# Locate all battery devices on the system
BATTERIES=$(echo "$UPOWER_LIST" | grep -i 'battery')

# Check if any batteries were found
if [ -z "$BATTERIES" ]; then
    echo "RESULT: No battery detected."
    echo "Note: This machine may be a desktop, or the battery is completely dead/disconnected."
else
    # Loop through each battery found (some laptops have two)
    for BAT in $BATTERIES; do
        echo -e "\n--- Device: $(basename $BAT) ---"
        
        # Display specific metrics: vendor, model, current state, charge %, full design vs actual, and overall capacity
        upower -i "$BAT" | grep -E "vendor:|model:|state:|percentage:|energy-full:|energy-full-design:|capacity:"
        
    done
fi

echo -e "\n=== END REPORT ==="
