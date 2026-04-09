#!/bin/bash
# Waybar custom module: shows VPN icon and active connection name

active_vpns=""

# Check openfortivpn (innflow)
if pgrep -f "openfortivpn.*login.innflow.com" > /dev/null 2>&1; then
    active_vpns+="innflow-vpn "
fi

# Check nmcli VPNs
for vpn in "UNI-VPN" "vpn"; do
    if nmcli connection show --active 2>/dev/null | grep -q "$vpn"; then
        active_vpns+="$vpn "
    fi
done

active_vpns=$(echo "$active_vpns" | xargs)

if [ -n "$active_vpns" ]; then
    echo "{\"text\": \"󰦝\", \"tooltip\": \"$active_vpns\", \"class\": \"connected\"}"
else
    echo "{\"text\": \"\", \"tooltip\": \"\", \"class\": \"disconnected\"}"
fi
