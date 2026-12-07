function _tide_item_dotnet
    type -q dotnet; or return
    # 對應 p10k DOTNET_VERSION_PROJECT_ONLY=true：往上層找 .NET 專案檔
    set -l dir $PWD
    while true
        set -l hits $dir/{*.csproj,*.fsproj,*.vbproj,*.sln,*.slnx} (path filter -f $dir/{global.json,project.json})
        if set -q hits[1]
            _tide_print_item dotnet $tide_dotnet_icon' ' (dotnet --version 2>/dev/null)
            return
        end
        test "$dir" = /; and return
        set dir (path dirname $dir)
    end
end
