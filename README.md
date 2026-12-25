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


### Opencode AGENTS.md 配置

把这份内容放在全局规则文件 ~/.config/opencode/AGENTS.md 中，这样所有新创建的 Rust 项目都会自动继承，连每个项目单独建文件都省了。

```markdown
# 构建与编译规范

- 在本项目中执行任何 Rust 编译、运行、测试或代码检查（build / test / check / clippy / run）前，**必须优先加载并严格遵循 `rust-whizzler-build` 技能**，使用 `whizzler` 替代原生 `cargo`。
- 若检测到系统未安装 `whizzler`，按 `rust-whizzler-build` 技能中的步骤自动下载安装，仅在安装失败时回退使用 `cargo`。

```

### Cargo 平替

windows 下可以试用这个方法
```
powershell -ExecutionPolicy Bypass -File .\cargo-mask.ps1
```

关闭当前的 PowerShell 窗口，重新打开一个新的 PowerShell，然后运行下面两行命令验证最终效果：
```powershell
# 1. 验证第一行是否为 C:\Users\Lenovo\.whizzler\bin\cargo.cmd
where.exe cargo

# 2. 验证通过 cargo 实际调用到了 whizzler（应输出 whizzler 的版本号）
cargo --version
```
请谨慎使用此类代码。
• 如果 where.exe cargo 第一行显示 C:\Users\Lenovo\.whizzler\bin\cargo.cmd，说明全局路径优先级已经生效。
• 如果 cargo --version 显示 whizzler 1.x.x，说明以后无论是你自己还是 OpenCode 运行 cargo build / cargo test，都会自动走 whizzler 了。


### 卸载运行与验证步骤

1. 执行脚本（在脚本所在目录打开 PowerShell 运行）：
```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall-whizzler.ps1
```
请谨慎使用此类代码。

2. 重启终端并验证：
关闭当前 PowerShell 窗口，重新打开一个新的 PowerShell，运行以下命令确认 cargo 已恢复为官方原版：
```powershell
where.exe cargo
cargo --version
```
请谨慎使用此类代码。

• 只要 where.exe cargo 显示的是 C:\Users\你的用户名\.cargo\bin\cargo.exe 且不再包含 .whizzler，即表示清理干净。
(注：如果你之前在某个单独的 Rust 项目中用方式二或方式三安装了 .opencode/skills/rust-whizzler-build，进入该项目目录执行 Remove-Item -Recurse -Force .opencode\skills\rust-whizzler-build 即可。)


## 许可证

Apache-2.0 License
