function _tide_item_vpn_ip
    # 對應 p10k VPN_IP_INTERFACE：utun / tailscale / wg / zt 等介面
    for line in (ifconfig 2>/dev/null)
        if set -l m (string match -rg '^((?:utun|tun|wg|gpd|tailscale|zt)\S*):' $line)
            set -f cur $m
        else if set -q cur; and set -l a (string match -rg '^\s+inet (\d+\.\d+\.\d+\.\d+)' $line)
            _tide_print_item vpn_ip $tide_vpn_ip_icon' ' $a
            return
        end
    end
end
