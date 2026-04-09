#!/bin/bash
# Rofi VPN selector - shows all VPNs with their status

dir="$HOME/.config/rofi"
theme='style-1'

# Build the list with status indicators
get_status() {
    local name="$1"
    if [ "$name" = "innflow-vpn" ]; then
        if pgrep -f "openfortivpn.*login.innflow.com" > /dev/null 2>&1; then
            echo "󰦝 "
        else
            echo "󰦞 "
        fi
    else
        if nmcli connection show --active 2>/dev/null | grep -q "$name"; then
            echo "󰦝 "
        else
            echo "󰦞 "
        fi
    fi
}

entries=""
entries+="$(get_status innflow-vpn)innflow-vpn\n"
entries+="$(get_status UNI-VPN)UNI-VPN\n"
entries+="$(get_status vpn)vpn"

chosen=$(echo -e "$entries" | rofi -dmenu -theme "${dir}/${theme}.rasi" -p "󰦝 " -lines 3)

[ -z "$chosen" ] && exit 1

# Extract VPN name (remove status icon prefix)
vpn_name=$(echo "$chosen" | sed 's/^[^ ]* //')

case "$vpn_name" in
    "innflow-vpn") ~/.config/rofi/vpn/innflow-vpn.sh ;;
    "UNI-VPN")     ~/.config/rofi/vpn/uni-vpn.sh ;;
    "vpn")         ~/.config/rofi/vpn/vpn.sh ;;
esac
