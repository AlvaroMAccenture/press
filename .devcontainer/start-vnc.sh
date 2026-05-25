#!/usr/bin/env bash
set -e

echo "🔧 Installing dependencies..."
sudo apk add --no-cache xvfb x11vnc fluxbox websockify novnc

# Fix X11 socket directory permissions for Alpine
echo "Setting up X11 socket directory..."
sudo mkdir -p /tmp/.X11-unix
sudo chmod 1777 /tmp/.X11-unix

echo "Starting virtual display..."
# Run Xvfb with authority file support (-auth auto)
Xvfb :1 -screen 0 1024x768x24 -auth /tmp/Xvfb-auth &
XVFB_PID=$!

# Give Xvfb time to initialize
sleep 2

# Check if Xvfb is still running
if ! kill -0 $XVFB_PID 2>/dev/null; then
    echo "Xvfb failed to start!"
    exit 1
fi

export DISPLAY=:1
export XAUTHORITY=/tmp/Xvfb-auth

echo "Starting window manager..."
fluxbox &
FLUXBOX_PID=$!

# Give fluxbox time to initialize
sleep 1

echo "Starting VNC server..."
x11vnc -display :1 -nopw -forever -shared -rfbport 5900 -auth /tmp/Xvfb-auth &
X11VNC_PID=$!

# Give x11vnc time to start and verify it's listening
sleep 2

if ! kill -0 $X11VNC_PID 2>/dev/null; then
    echo "x11vnc failed to start!"
    exit 1
fi

echo "Starting noVNC on port 6080..."
websockify --web=/usr/share/novnc 6080 localhost:5900 &
WEBSOCKIFY_PID=$!

sleep 1

echo ""
echo "GUI environment is ready!"
echo "Go to your Codespaces Ports tab, set port 6080 to Public, and open the link."
echo "Then run your software"
echo ""
echo "Process PIDs: Xvfb=$XVFB_PID, fluxbox=$FLUXBOX_PID, x11vnc=$X11VNC_PID, websockify=$WEBSOCKIFY_PID"
echo "To stop all processes, run: kill $XVFB_PID $FLUXBOX_PID $X11VNC_PID $WEBSOCKIFY_PID"
