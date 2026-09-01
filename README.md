# 🍎 Lifan's macOS Dotfiles (Powered by Chezmoi)

這套 Dotfiles 使用 [chezmoi](https://www.chezmoi.io/) 進行管理，支援一鍵配置新 Mac、Homebrew 套件同步、1Password 整合、Zsh/p10k、IdeaVim、Neovim 與 AI agent CLI（Claude Code / Gemini / Copilot）設定。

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
6. 還原 AI agent CLI 設定，並依 `.skill-lock.json` 重新安裝全域 agent skills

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

納管 Claude Code、Gemini/Antigravity、GitHub Copilot CLI 與 agent skills，**只收設定、不收執行期資料**
（`~/.claude` 光是對話紀錄與外掛就有 1.2G，全部排除在 `.chezmoiignore`）。

| 檔案 | 說明 |
| --- | --- |
| `dot_claude/CLAUDE.md` | Claude Code 全域指令 |
| `dot_claude/settings.json.tmpl` | statusline、啟用的 plugin 與 marketplace、主題（路徑以 `.chezmoi.homeDir` 樣板化） |
| `dot_gemini/GEMINI.md` | Gemini CLI 全域指令 |
| `dot_gemini/antigravity-cli/private_settings.json.tmpl` | Antigravity CLI 設定（telemetry、trustedWorkspaces） |
| `dot_copilot/copilot-instructions.md` | GitHub Copilot CLI 全域指令 |
| `dot_agents/dot_skill-lock.json` | 全域 agent skills 的 lock file |

### Skills 還原機制

skills 本體（約 3.3M）不進 git，改由 lock file 重建：
`run_onchange_after_install-skills.sh.tmpl` 會讀 `~/.agents/.skill-lock.json`，
把尚未安裝的 skill 依來源分組，呼叫 `npx skills add -g <source> -s <skills> -a claude -y` 裝回來，
並自動把 `git@github.com:owner/repo.git` 正規化成 `owner/repo`（走 HTTPS，不需 SSH 金鑰）。
已安裝的會跳過，可重複執行。

新增或更新 skill 後，記得把 lock file 重新納管：

```bash
chezmoi add ~/.agents/.skill-lock.json
```

### 沒有納管的東西

- `~/.claude.json` — 含 `oauthAccount`、`userID`、`machineID` 與所有本機專案路徑
- `~/.claude/plugins`（397M）— 由 `settings.json` 的 `enabledPlugins` 與 `extraKnownMarketplaces` 自動重裝
- `~/.claude/skills` — 由 skills CLI 建立的 symlink，指向 `~/.agents/skills`
- `~/.gemini/config/config.json` — 只含本機隨機產生的 `remoteControlHostname`
- 各家的 `projects/`、`sessions/`、`logs/`、`cache/`、`*.db` 等執行期資料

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
├── Brewfile                            # Homebrew 套件清單
├── dot_zshrc                           # Zsh 核心設定
├── dot_p10k.zsh                        # Powerlevel10k 主題
├── dot_zprofile                        # Zprofile (Homebrew / PATH)
├── dot_zshenv                          # Zshenv (Cargo / Rust)
├── dot_ideavimrc                       # JetBrains IdeaVim 設定
├── dot_gitconfig-company               # 公司專用 Git 設定
├── dot_claude/
│   ├── CLAUDE.md                       # Claude Code 全域指令
│   └── settings.json.tmpl              # Claude Code 設定（statusline / plugins / theme）
├── dot_gemini/
│   ├── GEMINI.md                       # Gemini CLI 全域指令
│   └── antigravity-cli/
│       └── private_settings.json.tmpl  # Antigravity CLI 設定
├── dot_copilot/
│   └── copilot-instructions.md         # GitHub Copilot CLI 全域指令
├── dot_agents/
│   └── dot_skill-lock.json             # 全域 agent skills lock file
├── private_dot_gitconfig               # Git 設定與 1Password 簽名
├── private_dot_ssh/
│   └── config                          # SSH Agent 設定
├── private_dot_config/
│   ├── btop/btop.conf                  # btop 系統監控設定
│   ├── gh/config.yml                   # GitHub CLI 設定
│   ├── iterm2/com.googlecode.iterm2.plist # iTerm2 完整設定（外觀、快捷鍵、Profile）
│   └── spotify-player/app.toml         # spotify-player CLI 設定
├── run_onchange_before_install-packages.sh.tmpl # Brewfile 變更時自動安裝套件
├── run_onchange_after_configure-macos.sh        # macOS 系統參數與 iTerm2 設定
└── run_onchange_after_install-skills.sh.tmpl    # 依 lock file 還原 agent skills
```

