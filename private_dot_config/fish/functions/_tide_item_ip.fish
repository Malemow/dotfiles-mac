function _tide_item_ip
    set -l iface (route -n get default 2>/dev/null | string match -rg 'interface: (\S+)')
    test -n "$iface"; or return
    set -l addr (ipconfig getifaddr $iface 2>/dev/null)
    test -n "$addr"; and _tide_print_item ip $tide_ip_icon' ' $addr
end
