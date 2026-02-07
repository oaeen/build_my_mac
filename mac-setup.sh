#!/bin/bash
#
# Mac 装机脚本 - 基于当前系统环境生成
# 适用于 macOS (Apple Silicon / arm64)
# 生成日期: 2026-02-07
#
# 使用方法:
#   chmod +x mac-setup.sh
#   ./mac-setup.sh
#

set -e

# ============================================================
# 颜色输出
# ============================================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

info()    { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
error()   { echo -e "${RED}[ERROR]${NC} $1"; }

# ============================================================
# 前置检查
# ============================================================
if [[ "$(uname -m)" != "arm64" ]]; then
    warn "此脚本针对 Apple Silicon (arm64) 优化，当前架构: $(uname -m)"
fi

info "开始 Mac 装机配置..."
echo ""

# ============================================================
# 1. 安装 Xcode Command Line Tools
# ============================================================
info "=== 1/7 Xcode Command Line Tools ==="
if xcode-select -p &>/dev/null; then
    success "Xcode Command Line Tools 已安装"
else
    info "正在安装 Xcode Command Line Tools..."
    xcode-select --install
    echo "请在弹窗中确认安装，完成后按回车继续..."
    read -r
fi

# ============================================================
# 2. 安装 Homebrew
# ============================================================
info "=== 2/7 Homebrew ==="
if command -v brew &>/dev/null; then
    success "Homebrew 已安装: $(brew --version | head -1)"
else
    info "正在安装 Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    # Apple Silicon 路径
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# 确保 brew 在 PATH 中
if [[ -f /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

brew update
echo ""

# ============================================================
# 3. Homebrew CLI 工具
# ============================================================
info "=== 3/7 Homebrew CLI 工具 ==="

BREW_FORMULAS=(
    ripgrep         # 高速文件内容搜索
    pcre2           # 正则表达式库
    mas             # Mac App Store 命令行工具
    git             # 版本控制
)

for formula in "${BREW_FORMULAS[@]}"; do
    # 跳过注释
    formula_name=$(echo "$formula" | awk '{print $1}')
    if brew list --formula "$formula_name" &>/dev/null; then
        success "$formula_name 已安装"
    else
        info "正在安装 $formula_name ..."
        brew install "$formula_name"
    fi
done
echo ""

# ============================================================
# 4. Homebrew Cask 应用 (可通过 brew 安装的 GUI 应用)
# ============================================================
info "=== 4/7 Homebrew Cask 应用 ==="

BREW_CASKS=(
    # --- 浏览器 ---
    google-chrome               # Chrome 浏览器
    google-chrome-canary        # Chrome Canary

    # --- 开发工具 ---
    visual-studio-code          # VS Code
    cursor                      # AI 代码编辑器
    jetbrains-toolbox           # JetBrains 全家桶管理器
    ghostty                     # 终端模拟器
    warp                        # AI 终端
    fork                        # Git 可视化客户端
    github-desktop              # GitHub Desktop
    docker                      # Docker Desktop
    orbstack                    # Docker/Linux 轻量替代
    beyond-compare              # 文件对比工具
    reqable                     # HTTP 调试工具

    # --- AI 工具 ---
    claude                      # Claude 桌面端
    chatgpt                     # ChatGPT 桌面端
    cherry-studio               # AI 聚合客户端
    ollama                      # 本地大模型

    # --- 效率工具 ---
    raycast                     # 启动器 (替代 Spotlight)
    maccy                       # 剪贴板管理器
    snipaste                    # 截图贴图工具
    keka                        # 解压缩工具
    ice                         # 菜单栏管理
    loop                        # 窗口管理
    topnotch                    # 刘海屏优化
    stats                       # 系统监控菜单栏
    monitor-control             # 外接显示器亮度控制
    aldente                     # 电池管理
    input-source-pro            # 输入法自动切换
    switchhosts                 # Hosts 文件管理

    # --- 社交通讯 ---
    telegram                    # Telegram
    wechat                      # 微信
    qq                          # QQ

    # --- 其他 ---
    notion                      # 笔记/知识库
    figma                       # 设计工具
    zoom                        # 视频会议
    codex                       # Codex

    # --- 以下 Cask 可能不在官方仓库，需手动安装 ---
    # flclash                   # 代理工具
    # lemon-cleaner             # 腾讯柠檬清理
    # awesun                    # 向日葵远程
    # typeless                  # 打字练习
    # port-killer               # 端口管理
    # fine-tune                 # 音频微调
)

for cask in "${BREW_CASKS[@]}"; do
    # 跳过注释行
    [[ "$cask" =~ ^# ]] && continue
    cask_name=$(echo "$cask" | awk '{print $1}')
    if brew list --cask "$cask_name" &>/dev/null; then
        success "$cask_name 已安装"
    else
        info "正在安装 $cask_name ..."
        brew install --cask "$cask_name" || warn "$cask_name 安装失败，可能需要手动安装"
    fi
done
echo ""

# ============================================================
# 5. 手动安装的应用提醒
# ============================================================
info "=== 5/7 需手动安装的应用 ==="
echo ""
warn "以下应用不在 Homebrew Cask 中，请手动下载安装:"
echo "  - FlClash (代理工具)         → https://github.com/chen08209/FlClash"
echo "  - 腾讯柠檬清理                → https://lemon.qq.com"
echo "  - 向日葵远程 (AweSun)         → https://sunlogin.oray.com"
echo "  - Typeless                    → 官网下载"
echo "  - PortKiller                  → GitHub 下载"
echo "  - FineTune                    → 官网下载"
echo "  - 小米互联服务                 → Mac App Store"
echo "  - HyperConnect                → 官网下载"
echo "  - 写作 (xiezuo)               → 官网下载"
echo "  - UU 加速器                   → https://uu.163.com"
echo "  - WPS Office                  → https://www.wps.cn"
echo "  - 微信输入法 (WeType)          → https://z.weixin.qq.com"
echo "  - OpenInEditor-Lite           → brew install --cask openineditor-lite"
echo "  - OpenInTerminal-Lite         → brew install --cask openinterminal-lite"
echo ""

# ============================================================
# 6. Node.js 环境 (nvm)
# ============================================================
info "=== 6/7 Node.js 环境 ==="

export NVM_DIR="$HOME/.nvm"

if [[ -s "$NVM_DIR/nvm.sh" ]]; then
    success "nvm 已安装"
    source "$NVM_DIR/nvm.sh"
else
    info "正在安装 nvm..."
    curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
    export NVM_DIR="$HOME/.nvm"
    source "$NVM_DIR/nvm.sh"
fi

# 安装 Node.js v24 (LTS)
if nvm ls 24 &>/dev/null; then
    success "Node.js v24 已安装"
else
    info "正在安装 Node.js v24 (LTS)..."
    nvm install 24
fi
nvm alias default 24
nvm use 24

success "Node.js: $(node --version)"
success "npm: $(npm --version)"
echo ""

# ============================================================
# 7. Rust 环境
# ============================================================
info "=== 7/7 Rust 开发环境 ==="

# 安装 rustup
if command -v rustup &>/dev/null; then
    success "rustup 已安装"
    rustup update stable
else
    info "正在安装 Rust (via rustup)..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
fi

success "rustc: $(rustc --version)"
success "cargo: $(cargo --version)"

# 安装交叉编译目标
info "安装交叉编译目标..."
RUST_TARGETS=(
    aarch64-apple-ios           # iOS 真机
    aarch64-apple-ios-sim       # iOS 模拟器
    aarch64-linux-android       # Android arm64
    aarch64-pc-windows-msvc     # Windows arm64
    x86_64-apple-darwin         # macOS x86_64
    x86_64-pc-windows-msvc      # Windows x86_64
)

for target in "${RUST_TARGETS[@]}"; do
    rustup target add "$target"
done
success "Rust 交叉编译目标已安装"

# 安装 Rust 组件
info "安装 Rust 组件..."
rustup component add clippy rustfmt
success "clippy + rustfmt 已安装"

# 安装 cargo 工具
info "安装 cargo 扩展工具..."
CARGO_TOOLS=(
    "cargo-ndk"     # Android NDK 编译辅助
    "cargo-xwin"    # Windows 交叉编译
)

for tool in "${CARGO_TOOLS[@]}"; do
    if cargo install --list | grep -q "^$tool "; then
        success "$tool 已安装"
    else
        info "正在安装 $tool ..."
        cargo install "$tool"
    fi
done
echo ""

# ============================================================
# 8. Claude Code CLI
# ============================================================
info "=== 额外: Claude Code CLI ==="
if command -v claude &>/dev/null; then
    success "Claude Code 已安装: $(claude --version 2>/dev/null)"
else
    info "正在安装 Claude Code..."
    npm install -g @anthropic-ai/claude-code
fi
echo ""

# ============================================================
# 9. JetBrains IDE (通过 Toolbox 安装)
# ============================================================
info "=== 额外: JetBrains IDE ==="
echo "  请通过 JetBrains Toolbox 安装以下 IDE:"
echo "  - Android Studio"
echo "  - CLion"
echo "  - RustRover"
echo ""

# ============================================================
# 完成
# ============================================================
echo ""
echo "============================================================"
success "🎉 Mac 装机脚本执行完毕!"
echo "============================================================"
echo ""
echo "已安装/配置:"
echo "  ✓ Homebrew + CLI 工具"
echo "  ✓ ${#BREW_CASKS[@]}+ GUI 应用 (via Homebrew Cask)"
echo "  ✓ Node.js v24 (via nvm)"
echo "  ✓ Rust stable + 交叉编译目标 (iOS/Android/Windows/macOS)"
echo "  ✓ cargo-ndk + cargo-xwin"
echo "  ✓ Claude Code CLI"
echo ""
echo "建议后续操作:"
echo "  1. 手动安装上述提醒中的应用"
echo "  2. 打开 JetBrains Toolbox 安装 Android Studio / CLion / RustRover"
echo "  3. 配置 Git: git config --global user.name / user.email"
echo "  4. 导入 SSH 密钥和 GPG 密钥"
echo "  5. 登录各应用账号并同步设置"
echo ""
