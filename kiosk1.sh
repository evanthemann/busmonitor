#!/bin/bash
export DISPLAY=:0
xset s off
xset -dpms
xset s noblank
chromium-browser --noerrdialogs --disable-infobars --kiosk https://www.goraleighlive.org/predictions/bustime:26/SOUTHBOUND/8287
