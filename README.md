# 🍎 Lifan's macOS Dotfiles (Powered by Chezmoi)

這套 Dotfiles 使用 [chezmoi](https://www.chezmoi.io/) 進行管理，支援一鍵配置新 Mac、Homebrew 套件同步、1Password 整合、Zsh/p10k、IdeaVim、Neovim 與 AI agent CLI（Claude Code / Gemini）設定。

---

## 🖥️ 終端機：iTerm2 或 kitty

同一份 dotfiles 支援兩套終端機設定，每台機器在 `chezmoi init` 時選一次 `terminal`，答案存在本機的 `~/.config/chezmoi/chezmoi.toml`（不進 git）：

| `terminal` | 終端機 | Shell / Prompt | 快捷叫出終端機 |
| --- | --- | --- | --- |
| `iterm2`（預設） | iTerm2 | Zsh + Oh My Zsh + Powerlevel10k | iTerm2 hotkey window |
| `kitty` | kitty | fish + fisher + tide（Zsh 設定仍保留） | skhd：`⌃I` 開關 kitty quick access terminal |

依選擇套用的內容：

| 項目 | `iterm2` | `kitty` |
| --- | --- | --- |
| Homebrew | `Brewfile` + `Brewfile.iterm2` | `Brewfile` + `Brewfile.kitty`（kitty、fish、fisher、skhd） |
| 設定檔 | `~/.config/iterm2/` | `~/.config/kitty/`、`~/.config/fish/`、`~/.skhdrc` |
| Claude Code hooks | iTerm2 `it2` 通知 hooks | 無 |
| macOS 偏好設定 | iTerm2 讀取 `~/.config/iterm2` | 無 |
| Zsh | 載入 iTerm2 shell integration | 無 |
| 腳本 | — | 預設 shell 改 fish、`fisher update`、套用 tide 外觀 |

實作方式：`.chezmoi.toml.tmpl` 用 `promptChoiceOnce` 問一次，`.chezmoiignore` 依 `.terminal` 略過另一套的檔案，其他差異用 `{{ if eq .terminal "kitty" }}` 樣板切換；kitty 專用腳本在 `iterm2` 時渲染成空白，chezmoi 會自動跳過。

### 換終端機

```bash
chezmoi init --prompt   # 重新回答 terminal
chezmoi apply
```

換掉後 chezmoi 只會**停止管理**另一套的檔案，不會刪除它們。

### kitty 專屬說明

- fish 只納管 `config.fish`（fzf.fish 快捷鍵，需在插件之後載入）、`fish_plugins`、`conf.d/*.fish`、`tide-config.fish`、自訂的 `tide-export`，以及自寫的 tide 狀態列項目 `functions/_tide_item_{cpu_arch,dotnet,ip,public_ip,ram,swap,vpn_ip}.fish`；fisher 裝的插件檔（tide、colored_man_pages、autopair、done、sponge、puffer-fish、plugin-git、abbreviation-tips、fzf.fish，含 `fish_mode_prompt.fish`）由 `fisher update` 依 `fish_plugins` 裝回。
- `fish_variables` 每台機器不同，不納管；只把其中 180 個 `tide_*` 外觀設定匯出到 `tide-config.fish`。
- 新增自寫的 tide 狀態列項目後，記得 `chezmoi add ~/.config/fish/functions/_tide_item_<name>.fish`，否則其他機器會找不到 function。
- 修改 tide 外觀：

```fish
tide configure   # 互動式選外觀
tide-export      # 匯出到 tide-config.fish 並 chezmoi add
```

再到 chezmoi 倉庫 commit、push，其他 kitty 機器 `chezmoi apply` 時會自動套用。

---

## 🚀 快速開始 (在新 Mac 上一鍵安裝)

在全新的 Mac 上，打開終端機只需執行一行指令：

```bash
# 會詢問 terminal（iterm2 / kitty）
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply Malemow/dotfiles-mac

# 或直接指定
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply --promptChoice terminal=kitty Malemow/dotfiles-mac
```

這會自動完成：
1. 下載並安裝 Homebrew 及所有工具與 App（依據 `Brewfile` 與 `Brewfile.<terminal>`）
2. 配置 Zsh、Oh My Zsh 插件與 Powerlevel10k 主題
3. 建立 Neovim 設定（自動同步 `Malemow/My-NeoVim` 倉庫）
4. 套用 macOS 最佳化系統偏好設定（鍵盤加速、Finder 顯示副檔名、Dock 動畫等）
5. 連結 Git 與 1Password SSH 簽署設定
6. 還原 AI agent CLI 設定
7. 選 `kitty` 時：預設 shell 改成 fish、`fisher update` 裝插件、套用 tide 外觀

### 已安裝過 dotfiles 的機器

**原本用 iTerm2（`main`）**：先 `chezmoi init` 讓它問 `terminal`（直接 Enter = `iterm2`，結果與之前相同），否則 apply 時會因缺少 `terminal` 而失敗：

```bash
chezmoi git -- pull && chezmoi init && chezmoi apply

# 想順便改用 kitty
chezmoi git -- pull && chezmoi init --promptChoice terminal=kitty && chezmoi apply
```

**曾切到舊的 `kitty` branch**：該 branch 已刪除並整合進 `main`，先切回 `main`：

```bash
chezmoi git -- fetch --prune && chezmoi git -- switch main && chezmoi git -- pull \
  && chezmoi init --promptChoice terminal=kitty && chezmoi apply
```

### 選 `kitty` 時的注意事項

1. **Command Line Tools 要夠新**：skhd 從原始碼編譯，太舊會出現 `Your Command Line Tools are too outdated`。先到「系統設定 → 一般 → 軟體更新」或用 `softwareupdate --list` 找到並安裝最新版，再重新 `chezmoi apply`。
2. **密碼**：預設 shell 改成 fish 時，可能要輸入 sudo 密碼（加進 `/etc/shells`）與登入密碼（`chsh`）。
3. **啟動 skhd**（全域快捷鍵，設定在 `~/.skhdrc`）：

   | 快捷鍵 | 動作 |
   | --- | --- |
   | `⌃I` | 開關 kitty quick access terminal |
   | `⌥T` | 開啟 / 切到 kitty |
   | `⌥B` | 開啟 / 切到 Zen 瀏覽器 |

   啟動服務：

   ```bash
   skhd --start-service
   ```

   到「系統設定 → 隱私權與安全性 → 輔助使用」打開 `skhd`（沒列出就按 ＋ 選 `/opt/homebrew/bin/skhd`，選檔時 `⌘⇧G` 可貼路徑），再：

   ```bash
   skhd --restart-service
   ```

   沒反應時看 `tail /tmp/skhd_$USER.err.log`。`brew upgrade` 更新 skhd 後可能要重新授權。

---

## 🛠️ 日常使用指南

### 1. 修改現有設定檔
建議使用 `chezmoi edit`，它會在編輯後自動幫你比對差異：

```bash
# 編輯 .zshrc
chezmoi edit ~/.zshrc

# 編輯 gitconfig
chezmoi edit ~/.gitconfig

# 編輯 IdeaVim
chezmoi edit ~/.ideavimrc
```

### 2. 新增檔案到 Dotfiles 管理
如果你在 `$HOME` 新增了工具設定檔想納入管理：

```bash
chezmoi add ~/.config/your-tool/config.toml
```

### 3. 查看變更與套用
```bash
# 查看本地檔案與 dotfiles 倉庫的差異
chezmoi diff

# 套用變更到當前系統
chezmoi apply
```

### 4. 更新 Homebrew 軟體清單
當你透過 `brew install` 或 `brew install --cask` 安裝了新軟體，可以隨時更新 `Brewfile`：

```bash
# 先 dump 到暫存檔，再把差異手動放進對應的檔案
brew bundle dump --file=/tmp/Brewfile.dump --force
diff /tmp/Brewfile.dump "$(chezmoi source-path)/Brewfile"
```

- 兩種終端機都要的套件 → `Brewfile`
- 只有 iTerm2 / kitty 用的 → `Brewfile.iterm2` / `Brewfile.kitty`
- fnm 裝的全域 npm 套件（例如 `corepack`）可能被 dump 進來，不用加

### 5. 提交與推送到 GitHub
進入 dotfiles 倉庫目錄進行 Git 操作：

```bash
chezmoi cd
git add .
git commit -m "feat: update dotfiles"
git push
exit
```

---

## 🤖 AI Agent CLI 設定

納管 Claude Code、Gemini/Antigravity，**只收設定、不收執行期資料**
（`~/.claude` 光是對話紀錄與外掛就有 1.2G，全部排除在 `.chezmoiignore`）。

| 檔案 | 說明 |
| --- | --- |
| `dot_claude/CLAUDE.md` | Claude Code 全域指令 |
| `.chezmoitemplates/claude-settings.json` | Claude Code 共用設定：hooks、主題、語言、autoMode（路徑以 `.chezmoi.homeDir` 樣板化） |
| `dot_claude/modify_settings.json` | 把共用設定合併進 `~/.claude/settings.json`，保留本機的 `enabledPlugins`、`extraKnownMarketplaces`、`pluginConfigs`、`statusLine` |
| `private_dot_config/claude-kit/manifest.json` | plugin / skill / MCP 清單，給 `claude-kit` 讀取（見下方） |
| `dot_local/bin/executable_claude-kit` | 依清單查看、選擇性安裝的 script |
| `dot_gemini/GEMINI.md` | Gemini CLI 全域指令 |
| `dot_gemini/antigravity-cli/private_settings.json.tmpl` | Antigravity CLI 設定（telemetry、trustedWorkspaces） |

### 沒有納管的東西

- `~/.claude.json` — 含 `oauthAccount`、`userID`、`machineID` 與所有本機專案路徑
- `~/.claude/plugins`（397M）、`~/.claude/skills`、MCP 設定 — 每台機器自行決定要裝什麼，用 `claude-kit` 安裝
- `~/.gemini/config/config.json` — 只含本機隨機產生的 `remoteControlHostname`
- 各家的 `projects/`、`sessions/`、`logs/`、`cache/`、`*.db` 等執行期資料

### claude-kit：選擇性安裝 plugin / skill / MCP

chezmoi **不會**自動安裝任何 plugin、skill 或 MCP，只會放好 `claude-kit` 和清單
`~/.config/claude-kit/manifest.json`。每台機器自己看狀態、挑要裝的：

```bash
claude-kit list                      # 全部項目：✓ 已安裝 / ✗ 未安裝，另列「本機有、清單沒列」的項目
claude-kit list skill --missing      # 只看某一類（plugin / skill / mcp），可加 --missing / --installed
claude-kit install                   # 用 fzf 從未安裝的項目挑選（Tab 多選）
claude-kit install plugin:prisma@anthropic-plugin-directory skill:vue mcp:drawio
```

ID 格式：`plugin:<name>@<marketplace>`、`skill:<name>`、`mcp:<name>`。

所有項目都已安裝時，`claude-kit install` 不會開選單，只顯示提示。

| 環境變數 | 用途 |
| --- | --- |
| `CLAUDE_KIT_MANIFEST` | 改用其他清單檔（預設 `~/.config/claude-kit/manifest.json`） |
| `CLAUDE_KIT_FZF_OPTS` | 傳給 fzf 的額外參數，例如預先填好搜尋字或不開互動畫面直接篩選 |

```bash
# 開選單時預先搜尋 vercel
CLAUDE_KIT_FZF_OPTS="--query=vercel" claude-kit install

# 不開互動畫面：精確篩出 skill:antfu-query 並安裝（測試用）
CLAUDE_KIT_FZF_OPTS="--exact --filter=skill:antfu-query" claude-kit install

# 在空的 HOME 預覽完整選單（Esc 離開不會安裝）
HOME=$(mktemp -d) claude-kit install
```

| 類型 | 安裝方式 | 判斷已安裝 |
| --- | --- | --- |
| plugin | 需要時先 `claude plugin marketplace add`，再 `claude plugin install` | `~/.claude/plugins/installed_plugins.json` |
| skill | `npx skills add <source> -s <name> -g -a claude-code`，同 source 一次裝 | `~/.claude/skills/<name>/SKILL.md` |
| mcp | `claude mcp add-json -s user` | `~/.claude.json` 頂層的 `mcpServers` |

- **MCP 只收 user scope**：清單裡的 MCP 到哪個目錄都能用。綁定專案目錄的 local MCP（例如公司專案的 dbhub、translate）換台電腦不一定能用，不放進清單，`list` 也不會列出來，各台自己用 `claude mcp add` 加。
- **密鑰不進 git**：MCP 若需要 header，在清單用 `headers_env` 只記環境變數名稱，沒設就在安裝時互動輸入。
- **新增項目**：在某台裝了新東西後，`claude-kit list` 會列在最下面，手動補進 `manifest.json` 再 commit。
- **只裝不刪**：從清單拿掉的項目不會自動從各台機器移除，要自己 `claude plugin uninstall` / `npx skills remove` / `claude mcp remove`。
- 依賴：`jq`（macOS 內建 `/usr/bin/jq`）、`fzf`（互動挑選，Brewfile）、`npx`（裝 skills，Node 由 Brewfile 的 `fnm` 安裝）；相容 macOS 內建的 bash 3.2。

---

## 🔐 1Password 與敏感資訊管理

本配置已整合 1Password：
- **Git 簽名**：透過 `op-ssh-sign` 自動使用 1Password 進行 SSH 簽名。
- **SSH 連線**：`~/.ssh/config` 預設掛載 1Password SSH Agent。
- **動態密鑰（選用）**：若需在 `.zshrc` 或環境變數注入 API Token，可將檔案改為 `.tmpl` 並使用 `{{ (onepasswordItemFields "ItemName" "credential" "" "").value }}`。

---

## 📁 目錄結構

```text
~/.local/share/chezmoi/
├── .chezmoiexternal.toml               # 自動下載 Oh-My-Zsh / 插件 / Neovim 倉庫
├── .chezmoiignore                      # 避免同步到 $HOME 的檔案；依 terminal 略過另一套設定
├── .chezmoitemplates/
│   └── claude-settings.json            # Claude Code 共用設定（給 modify_settings.json 使用）
├── .chezmoi.toml.tmpl                  # init 時選 terminal（iterm2 / kitty）
├── Brewfile                            # Homebrew 共用套件
├── Brewfile.iterm2                     # [iterm2] iTerm2
├── Brewfile.kitty                      # [kitty] kitty、fish、fisher、skhd
├── dot_zshrc                           # Zsh 核心設定
├── dot_p10k.zsh                        # Powerlevel10k 主題
├── dot_zprofile                        # Zprofile (Homebrew / PATH)
├── dot_zshenv                          # Zshenv (Cargo / Rust)
├── dot_ideavimrc                       # JetBrains IdeaVim 設定
├── dot_gitconfig-company               # 公司專用 Git 設定
├── dot_skhdrc                          # [kitty] skhd 全域快捷鍵
├── dot_claude/
│   ├── CLAUDE.md                       # Claude Code 全域指令
│   └── modify_settings.json            # 合併共用設定，保留本機 plugin / statusline
├── dot_gemini/
│   ├── GEMINI.md                       # Gemini CLI 全域指令
│   └── antigravity-cli/
│       └── private_settings.json.tmpl  # Antigravity CLI 設定
├── private_dot_gitconfig               # Git 設定與 1Password 簽名
├── private_dot_ssh/
│   └── config                          # SSH Agent 設定
├── dot_local/bin/
│   └── executable_claude-kit           # plugin / skill / MCP 查看與選擇性安裝
├── private_dot_config/
│   ├── btop/btop.conf                  # btop 系統監控設定
│   ├── claude-kit/manifest.json        # claude-kit 的安裝清單
│   ├── fish/                           # [kitty] fish 設定（conf.d、fish_plugins、tide-config）
│   ├── gh/config.yml                   # GitHub CLI 設定
│   ├── iterm2/com.googlecode.iterm2.plist # [iterm2] iTerm2 完整設定（外觀、快捷鍵、Profile）
│   ├── kitty/                          # [kitty] kitty 終端機設定
│   └── zsh/conf.d/20-tools.zsh.tmpl    # 工具設定（[iterm2] 載入 shell integration）
├── run_onchange_before_install-packages.sh.tmpl # Brewfile 變更時自動安裝套件
├── run_onchange_after_configure-macos.sh.tmpl   # macOS 系統參數（[iterm2] iTerm2 偏好設定）
├── run_onchange_after_set-default-shell.sh.tmpl # [kitty] 預設 shell 改成 fish
├── run_onchange_after_fisher-update.sh.tmpl     # [kitty] fish_plugins 變動時 fisher update
└── run_onchange_after_tide-config.sh.tmpl       # [kitty] tide-config.fish 變動時套用 tide 外觀
```

