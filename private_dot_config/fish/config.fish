# 需在 conf.d/fzf.fish 之後執行，否則會被其預設綁定覆蓋
if status is-interactive
    fzf_configure_bindings --directory=ctrl-t
end
