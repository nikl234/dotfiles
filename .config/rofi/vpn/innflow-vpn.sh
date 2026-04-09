#!/bin/bash
# Toggle innflow VPN (openfortivpn with SAML)

VPN_NAME="innflow-vpn"
LOG="/tmp/openfortivpn.log"

# Check if already connected
if pgrep -f "openfortivpn.*login.innflow.com" > /dev/null 2>&1; then
    sudo pkill -f "openfortivpn.*login.innflow.com"
    notify-send "󰦞 VPN" "Disconnected from $VPN_NAME"
else
    # Start openfortivpn in background, log output
    sudo openfortivpn login.innflow.com --saml-login \
        --trusted-cert 7123e8826d7e5b781e0b7e0daeeb62162e40824cc1a4ad572641278adace00c0 \
        > "$LOG" 2>&1 &

    # Wait for SAML URL to appear in output
    for i in $(seq 1 15); do
        SAML_URL=$(grep -oP "Authenticate at '\K[^']+" "$LOG" 2>/dev/null)
        if [ -n "$SAML_URL" ]; then
            firefox "$SAML_URL" &
            break
        fi
        sleep 1
    done

    if [ -z "$SAML_URL" ]; then
        notify-send "󰦞 VPN" "Failed to get SAML URL"
        exit 1
    fi

    # Wait for tunnel to come up
    for i in $(seq 1 60); do
        if ip link show ppp0 &>/dev/null; then
            notify-send "󰦝 VPN" "Connected to $VPN_NAME"
            exit 0
        fi
        sleep 1
    done

    notify-send "󰦞 VPN" "Timed out connecting to $VPN_NAME"
fi
