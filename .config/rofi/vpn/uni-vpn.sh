#!/bin/bash
# Toggle UNI-VPN via NetworkManager

VPN_NAME="UNI-VPN"

if nmcli connection show --active | grep -q "$VPN_NAME"; then
    nmcli connection down "$VPN_NAME"
    notify-send "󰦞 VPN" "Disconnected from $VPN_NAME"
else
    nmcli connection up "$VPN_NAME" && \
        notify-send "󰦝 VPN" "Connected to $VPN_NAME" || \
        notify-send "󰦞 VPN" "Failed to connect to $VPN_NAME"
fi
