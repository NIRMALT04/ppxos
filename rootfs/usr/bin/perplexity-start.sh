#!/bin/bash
# PerplexityOS Startup Script
# Launches X11 and Chromium in full kiosk mode

set -e

# Logging
exec > >(logger -t perplexity-start) 2>&1

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

log "Starting PerplexityOS kiosk mode..."

# Wait for network connectivity
wait_for_network() {
    log "Waiting for network connectivity..."
    local max_attempts=30
    local attempt=1
    
    while [ $attempt -le $max_attempts ]; do
        if ping -c 1 -W 2 8.8.8.8 >/dev/null 2>&1; then
            log "Network connectivity established"
            return 0
        fi
        
        log "Network attempt $attempt/$max_attempts failed, retrying in 2 seconds..."
        sleep 2
        attempt=$((attempt + 1))
    done
    
    log "WARNING: Could not establish network connectivity after $max_attempts attempts"
    return 1
}

# Configure and start X server
start_x_server() {
    log "Starting X server..."
    
    # Create minimal xorg.conf
    cat > /tmp/xorg.conf << 'EOF'
Section "ServerLayout"
    Identifier "PerplexityOS"
    Screen 0 "Screen0"
EndSection

Section "Screen"
    Identifier "Screen0"
    Monitor "Monitor0"
    Device "Device0"
    DefaultDepth 24
EndSection

Section "Monitor"
    Identifier "Monitor0"
    HorizSync 30-70
    VertRefresh 50-75
EndSection

Section "Device"
    Identifier "Device0"
    Driver "vesa"
EndSection
EOF

    # Start X server with minimal config
    export DISPLAY=:0
    Xorg :0 -config /tmp/xorg.conf -nolisten tcp -noreset +extension GLX +extension RANDR +extension RENDER &
    
    # Wait for X server to be ready
    local max_wait=10
    local wait_count=0
    
    while [ $wait_count -lt $max_wait ]; do
        if xdpyinfo >/dev/null 2>&1; then
            log "X server is ready"
            break
        fi
        sleep 1
        wait_count=$((wait_count + 1))
    done
    
    if [ $wait_count -eq $max_wait ]; then
        log "ERROR: X server failed to start properly"
        return 1
    fi
}

# Launch Chromium in kiosk mode
start_chromium() {
    log "Starting Chromium in kiosk mode..."
    
    # Set up Chrome user data directory
    export CHROME_USER_DATA_DIR="/tmp/chrome-data"
    mkdir -p "$CHROME_USER_DATA_DIR"
    
    # Chromium flags for kiosk mode
    local chrome_flags=(
        --kiosk
        --no-default-browser-check
        --no-first-run
        --disable-infobars
        --disable-session-crashed-bubble
        --disable-dev-shm-usage
        --no-sandbox
        --disable-gpu-sandbox
        --disable-software-rasterizer
        --disable-background-timer-throttling
        --disable-backgrounding-occluded-windows
        --disable-renderer-backgrounding
        --disable-features=TranslateUI,BlinkGenPropertyTrees
        --disable-ipc-flooding-protection
        --user-data-dir="$CHROME_USER_DATA_DIR"
        --window-position=0,0
        --window-size=1920,1080
        --start-fullscreen
        --app=https://www.perplexity.ai
    )
    
    # Wait a moment for X to fully initialize
    sleep 2
    
    # Hide cursor after a few seconds
    (sleep 5 && unclutter -idle 1 -root &) >/dev/null 2>&1 || true
    
    # Launch Chromium
    exec chromium "${chrome_flags[@]}"
}

# Main execution
main() {
    log "PerplexityOS initialization starting..."
    
    # Wait for network (non-blocking)
    wait_for_network || log "Continuing without network..."
    
    # Start X server
    start_x_server || {
        log "ERROR: Failed to start X server"
        exit 1
    }
    
    # Small delay to ensure everything is ready
    sleep 3
    
    # Start Chromium kiosk
    start_chromium
}

# Trap signals for clean shutdown
trap 'log "Received shutdown signal, cleaning up..."; killall Xorg chromium 2>/dev/null || true; exit 0' TERM INT

# Run main function
main "$@"
