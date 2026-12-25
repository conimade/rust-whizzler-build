# rust-whizzler-build

让 AI Coding Agent（OpenCode / Claude Code / Cursor / Codex 等）在 Rust 项目中优先使用 [Whizzler](https://github.com/WhizzleWhizzle/whizzler) 替代原生 `cargo` 进行编译、测试与静态检查，并在环境未安装 `whizzler` 时自动执行官方安装流程。

## 功能特性

- **自动检测与一键安装**：构建前自动检查 `whizzler` 是否就绪；未安装时按操作系统（macOS / Linux / Windows）自动下载官方安装包并验证。
- **安全回退机制**：仅当网络受限或架构不支持导致安装失败时，自动平滑回退到标准 `cargo`，不阻塞开发任务。
- **全工作流命令映射**：覆盖 `build`、`build --release`、`test`、`check`、`clippy`、`run` 等常用指令，包含原地二进制热修补与全程序优化。
- **兼容性兜底参数**：内置 `--codegen llvm` 单次回退参数、`WHIZZLER_STRICT=1` 严格模式及工作池排查指令。

## 安装与使用

### 方式一：OpenCode 全局安装（推荐）

将仓库克隆或复制 `SKILL.md` 到 OpenCode 全局技能目录：

####  Linux
```bash
git clone https://github.com/conimade/rust-whizzler-build.git ~/.config/opencode/skills/rust-whizzler-build
```

#### Windows
```powershell
# 1. 创建目标目录（如果已存在不会报错）
New-Item -ItemType Directory -Force -Path "$HOME\.config\opencode\skills" | Out-Null

# 2. 克隆完整仓库地址到目标路径
git clone  https://github.com/conimade/rust-whizzler-build.git "$HOME\.config\opencode\skills\rust-whizzler-build"

```

### 方式二：单个项目内安装

在你的 Rust 项目根目录下执行：

```bash
mkdir -p .opencode/skills
git clone https://github.com/conimade/rust-whizzler-build.git .opencode/skills/rust-whizzler-build
```

### 方式三：作为 Git Submodule 引入

```bash
git submodule add https://github.com/conimade/rust-whizzler-build.git .opencode/skills/rust-whizzler-build
```

### OpenCode 权限配置（可选）

如果 `opencode.json` 启用了严格的技能或终端审批策略，可添加以下配置放行该 Skill：

```json
{
  "$schema": "https://opencode.ai/config.json",
  "permission": {
    "skill": {
      "rust-whizzler-build": "allow"
    }
  }
}
```

## 许可证

Apache-2.0 License
