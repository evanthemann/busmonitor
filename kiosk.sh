#!/bin/bash
export DISPLAY=:0
xset s off
xset -dpms
xset s noblank

# Define the URLs you want to alternate between
URL1="https://www.goraleighlive.org/predictions/bustime:26/SOUTHBOUND/8287"
URL2="https://www.goraleighlive.org/predictions/bustime:9/INBOUND/9322"

# Open Chromium with the first URL in kiosk mode
chromium-browser --noerrdialogs --disable-infobars --disable-session-crashed-bubble --disable-extensions --disable-gpu --disk-cache-size=104857600 --media-cache-size=104857600 --kiosk "$URL1" &

# Get the process ID of Chromium
CHROMIUM_PID=$!

# Run the loop to alternate between URLs every 2 minutes
# while true; do
    # Wait for 2 minutes
    sleep 120

    # Clear chromium cache
    rm -rf ~/.cache/chromium

    # Kill the current Chromium window (this will close it)
    pkill -f chromium-browser 

    # Wait for 15 seconds
    sleep 15

    # Alternate to the second URL and open a new window
    chromium-browser --noerrdialogs --disable-infobars --disable-session-crashed-bubble --disable-extensions --disable-gpu --disk-cache-size=104857600 --media-cache-size=104857600 --kiosk "$URL2" &
    
    # Wait for 2 minutes again
    sleep 120

    # Kill the current Chromium window again
    pkill -f chromium-browser

    # Wait for 15 seconds
    sleep 15

    # Switch back to the first URL and open a new window
    chromium-browser --noerrdialogs --disable-infobars --disable-session-crashed-bubble --disable-extensions --disable-gpu --disk-cache-size=104857600 --media-cache-size=104857600 --kiosk "$URL1" &
# done
