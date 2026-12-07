function tide-export -d "匯出目前的 tide 設定到 tide-config.fish 並同步到 chezmoi"
    set -l file $__fish_config_dir/tide-config.fish
    begin
        echo "# tide 外觀設定（由 tide-export 產生，請勿手動編輯）"
        echo "# 改外觀：tide configure → tide-export → 到 chezmoi 倉庫 commit"
        for name in (set --universal --names | string match 'tide_*')
            echo set -U $name (string escape -- $$name)
        end
    end >$file
    echo "已匯出 "(count (set --universal --names | string match 'tide_*'))" 個 tide 設定到 $file"

    if type -q chezmoi
        chezmoi add $file
        and echo "已同步到 chezmoi："(chezmoi source-path $file)
    end
end
