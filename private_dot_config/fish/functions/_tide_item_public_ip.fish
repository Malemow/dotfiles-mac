function _tide_item_public_ip
    # 對應 p10k public_ip：結果快取 5 分鐘，過期時在背景更新，不阻塞提示
    set -l cache ~/.cache/tide_public_ip
    set -l age 999999
    test -f $cache; and set age (math (date +%s) - (stat -f %m $cache))
    if test $age -gt 300
        mkdir -p ~/.cache
        touch $cache # 先更新時間戳，避免同時發出多個查詢
        command sh -c '
            ip=$(dig +short +time=1 +tries=1 myip.opendns.com @resolver1.opendns.com 2>/dev/null | grep -E "^[0-9.]+$")
            [ -z "$ip" ] && ip=$(curl -fsS --max-time 2 https://v4.ident.me 2>/dev/null)
            echo "$ip" > "$1.tmp" && mv "$1.tmp" "$1"
        ' sh $cache >/dev/null 2>&1 &
        disown
    end
    read -l ip <$cache 2>/dev/null
    test -n "$ip"; and _tide_print_item public_ip $tide_public_ip_icon' ' $ip
end
