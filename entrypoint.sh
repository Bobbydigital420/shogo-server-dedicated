#!/bin/bash
set -e

# 1. Start the invisible X-Server (Screen :1, 1024x768 resolution)
Xvfb :1 -screen 0 1024x768x16 &

# 2. Start the window manager so we can control the Shogo window layout
export DISPLAY=:1
fluxbox &

# 3. Start the VNC server to capture our invisible display
x11vnc -display :1 -nopw -forever -listen 0.0.0.0 -rfbport 5900 &

# 4. Start the web-proxy so you can see the VNC desktop inside a regular web browser
websockify --web=/usr/share/novnc/ 8080 0.0.0.0:5900 &

# === THE TIMING FIX ===
# Wait for the X-Server socket to actually appear in /tmp before letting Wine launch
echo "Waiting for X-Server virtual display to initialize..."
until [ -e /tmp/.X11-unix/X1 ]; do
    sleep 0.1
done
echo "X-Server is ready!"
# ======================

# Move context directly into the game folder before running Wine
cd /shogo/game

# 5. Hand execution over to Wine (prefixed with ARCH_EMU_PREFIX for multi-arch runtime integrity)
echo "Starting Shogo Dedicated Server with arguments: ${SERVER_ARGS:-None} $@"
exec ${ARCH_EMU_PREFIX} wine ShogoSrv.exe ${SERVER_ARGS:-} "$@"
