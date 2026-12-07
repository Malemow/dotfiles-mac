function _tide_item_ram
    # 可用記憶體 = free + inactive + speculative pages
    set -l vm (vm_stat)
    set -l psize (string match -rg 'page size of (\d+)' $vm[1])
    set -l pages 0
    for key in free inactive speculative
        set -l n (string match -rg "^Pages $key:\s+(\d+)" $vm)
        test -n "$n"; and set pages (math $pages + $n)
    end
    _tide_print_item ram $tide_ram_icon' ' (math -s1 "$pages * $psize / 1073741824")G
end
