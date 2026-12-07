# 🍎 Lifan's macOS Dotfiles (Powered by Chezmoi)

這套 Dotfiles 使用 [chezmoi](https://www.chezmoi.io/) 進行管理，支援一鍵配置新 Mac、Homebrew 套件同步、1Password 整合、Zsh/p10k、IdeaVim、Neovim 與 AI agent CLI（Claude Code / Gemini / Copilot）設定。

---

## 🐱 另一套設定：`kitty` branch

除了這個 `main`（iTerm2 + Zsh + Powerlevel10k），倉庫還有一個長期並存的 [`kitty`](https://github.com/Malemow/dotfiles-mac/tree/kitty) branch，**不會合併回 `main`**：

| Branch | 終端機 | Shell / Prompt | 快捷叫出終端機 |
| --- | --- | --- | --- |
| `main` | iTerm2 | Zsh + Oh My Zsh + Powerlevel10k | iTerm2 hotkey window |
| `kitty` | kitty | fish + fisher + tide（Zsh 設定仍保留） | skhd：`⌃I` 開關 kitty quick access terminal |

```bash
# 新 Mac 直接裝 kitty 版
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply --branch kitty Malemow/dotfiles-mac

# 已安裝的機器切換到 kitty 版 / 切回 main
chezmoi git -- switch kitty && chezmoi apply
chezmoi git -- switch main && chezmoi apply
```

`kitty` 版的完整說明（納管哪些檔案、fish 首次設定、如何同步 `main` 的更新）請看 [`kitty` branch 的 README](https://github.com/Malemow/dotfiles-mac/blob/kitty/README.md)。

---

## 🚀 快速開始 (在新 Mac 上一鍵安裝)

在全新的 Mac 上，打開終端機只需執行一行指令：

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --apply Malemow/dotfiles-mac
```

這會自動完成：
1. 下載並安裝 Homebrew 及所有工具與 App（依據 `Brewfile`）
2. 配置 Zsh、Oh My Zsh 插件與 Powerlevel10k 主題
3. 建立 Neovim 設定（自動同步 `Malemow/My-NeoVim` 倉庫）
4. 套用 macOS 最佳化系統偏好設定（鍵盤加速、Finder 顯示副檔名、Dock 動畫等）
5. 連結 Git 與 1Password SSH 簽署設定
6. 還原 AI agent CLI 設定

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
# 重新產生 Brewfile 到 source 倉庫
brew bundle dump --file="$(chezmoi source-path)/Brewfile" --force
```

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

納管 Claude Code、Gemini/Antigravity、GitHub Copilot CLI，**只收設定、不收執行期資料**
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
| `dot_copilot/copilot-instructions.md` | GitHub Copilot CLI 全域指令 |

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
├── .chezmoiignore                      # 避免同步到 $HOME 的檔案（如 README、Brewfile 等）
├── .chezmoitemplates/
│   └── claude-settings.json            # Claude Code 共用設定（給 modify_settings.json 使用）
├── Brewfile                            # Homebrew 套件清單
├── dot_zshrc                           # Zsh 核心設定
├── dot_p10k.zsh                        # Powerlevel10k 主題
├── dot_zprofile                        # Zprofile (Homebrew / PATH)
├── dot_zshenv                          # Zshenv (Cargo / Rust)
├── dot_ideavimrc                       # JetBrains IdeaVim 設定
├── dot_gitconfig-company               # 公司專用 Git 設定
├── dot_claude/
│   ├── CLAUDE.md                       # Claude Code 全域指令
│   └── modify_settings.json            # 合併共用設定，保留本機 plugin / statusline
├── dot_gemini/
│   ├── GEMINI.md                       # Gemini CLI 全域指令
│   └── antigravity-cli/
│       └── private_settings.json.tmpl  # Antigravity CLI 設定
├── dot_copilot/
│   └── copilot-instructions.md         # GitHub Copilot CLI 全域指令
├── private_dot_gitconfig               # Git 設定與 1Password 簽名
├── private_dot_ssh/
│   └── config                          # SSH Agent 設定
├── dot_local/bin/
│   └── executable_claude-kit           # plugin / skill / MCP 查看與選擇性安裝
├── private_dot_config/
│   ├── btop/btop.conf                  # btop 系統監控設定
│   ├── claude-kit/manifest.json        # claude-kit 的安裝清單
│   ├── gh/config.yml                   # GitHub CLI 設定
│   └── iterm2/com.googlecode.iterm2.plist # iTerm2 完整設定（外觀、快捷鍵、Profile）
├── run_onchange_before_install-packages.sh.tmpl # Brewfile 變更時自動安裝套件
└── run_onchange_after_configure-macos.sh        # macOS 系統參數與 iTerm2 設定
```

