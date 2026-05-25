# claude-busmonitor

A Raspberry Pi kiosk that displays GoRaleigh bus arrival predictions for two bus stops in Chromium full-screen.

This repo is a snapshot pulled off a retired Pi's SD card (Raspberry Pi OS Bookworm, image dated 2024-11-19, user `pancake`).

## Files

| File | What it is |
|---|---|
| `kiosk.sh` | Main script. Opens Chromium kiosk, alternates between two stop URLs every 2 minutes. |
| `kiosk1.sh` | Simpler single-stop variant (just URL1, no alternation). Not used by the autostart wiring; appears to be an earlier version. |
| `kiosk.desktop` | XDG autostart entry. Was at `/etc/xdg/autostart/kiosk.desktop` on the Pi; systemd auto-generates a user unit (`app-kiosk@autostart.service`) from it. |
| `crontab.txt` | The `pancake` user's crontab (display power schedule, hourly restart, daily reboot). |

## How it was wired up

1. **Boot** → desktop session starts → systemd-xdg-autostart-generator reads `kiosk.desktop` → runs `~/kiosk.sh`.
2. **Cron** layers on top:
   - `0 6 * * *` — turn display on (`vcgencmd display_power 1`)
   - `0 22 * * *` — turn display off
   - `0 * * * *` — `pkill chromium-browser && ~/kiosk.sh` (hourly restart)
   - `0 4 * * *` — `sudo reboot` (nightly)

Also depended on the `unclutter` package (`/etc/default/unclutter` set `EXTRA_OPTS="-idle 1 -root"`) to hide the mouse cursor after 1 second.

## Known quirks

- **`kiosk.sh` only runs one cycle.** The outer `while true; do ... done` is commented out, so the script does URL1 → 2min → URL2 → 2min → URL1 → exit. After ~6 minutes, Chromium stays on URL1 until something restarts it.
- **The hourly restart was broken on the Pi.** Crontab referenced `/home/pi/kiosk.sh` but the user is `pancake`. Fixed in this repo. The nightly 4am reboot was the de-facto recovery.
- **Hardcoded user `pancake`** in both `kiosk.desktop` and `crontab.txt`. Adjust for any new Pi with a different username.
- **X11 assumptions.** Script sets `DISPLAY=:0` and uses `xset`. Pi OS Bookworm defaults to Wayland on Pi 4/5; on this hardware the desktop must have been running X11 (Wayfire/Labwc would ignore these calls).

## Reinstalling on a fresh Pi

```bash
# place scripts in home dir
cp kiosk.sh kiosk1.sh ~/
chmod +x ~/kiosk.sh ~/kiosk1.sh

# autostart (edit Exec= path if username differs)
sudo cp kiosk.desktop /etc/xdg/autostart/kiosk.desktop

# install crontab (edit paths if username differs)
crontab crontab.txt

# kiosk niceties
sudo apt install unclutter
```

## Bus stops

- URL1 — Route 26 SOUTHBOUND, stop 8287
- URL2 — Route 9 INBOUND, stop 9322
