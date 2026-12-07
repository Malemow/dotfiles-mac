function _tide_item_swap
    set -l used (sysctl -n vm.swapusage | string match -rg 'used = ([\d.]+)M')
    test -n "$used"; or return
    _tide_print_item swap $tide_swap_icon' ' (math -s1 "$used / 1024")G
end
