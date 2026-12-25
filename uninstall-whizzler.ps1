# uninstall-whizzler.ps1
$ErrorActionPreference = "SilentlyContinue"

Write-Host "=== 开始卸载 Whizzler 及 rust-whizzler-build 配置 ===" -ForegroundColor Cyan

# 1. 清理用户环境变量 Path 中的 .whizzler 路径
$whizzlerBin = Join-Path $HOME ".whizzler\bin"
$whizzlerRoot = Join-Path $HOME ".whizzler"
$currentUserPath = [Environment]::GetEnvironmentVariable("Path", "User")

if ($currentUserPath) {
    $pathItems = $currentUserPath -split ';' | Where-Object {
        $_ -ne "" -and
        $_ -ne $whizzlerBin -and
        $_ -ne $whizzlerRoot -and
        $_ -notlike "*\.whizzler*"
    }
    $newUserPath = $pathItems -join ';'
    [Environment]::SetEnvironmentVariable("Path", $newUserPath, "User")
    Write-Host "[1/4] 已从用户 Path 环境变量中移除 .whizzler 路径" -ForegroundColor Green
}

# 2. 删除 .whizzler 主目录（包含 whizzler.exe 和 cargo.cmd 劫持脚本）
if (Test-Path $whizzlerRoot) {
    Remove-Item -Path $whizzlerRoot -Recurse -Force
    Write-Host "[2/4] 已删除目录: $whizzlerRoot" -ForegroundColor Green
} else {
    Write-Host "[2/4] 未检测到 $whizzlerRoot，跳过" -ForegroundColor DarkGray
}

# 3. 删除 OpenCode 全局技能目录
$skillPath = Join-Path $HOME ".config\opencode\skills\rust-whizzler-build"
if (Test-Path $skillPath) {
    Remove-Item -Path $skillPath -Recurse -Force
    Write-Host "[3/4] 已删除 OpenCode 全局技能: $skillPath" -ForegroundColor Green
} else {
    Write-Host "[3/4] 未检测到全局技能目录，跳过" -ForegroundColor DarkGray
}

# 4. 清理当前进程环境变量并检查遗留配置文件
$env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")

$agentsFile = Join-Path $HOME ".config\opencode\AGENTS.md"
$opencodeJson = Join-Path $HOME ".config\opencode\opencode.json"

Write-Host "[4/4] 检查全局规则文件..." -ForegroundColor Cyan
if (Test-Path $agentsFile) {
    $content = Get-Content $agentsFile -Raw
    if ($content -match "rust-whizzler-build") {
        Write-Host "  -> 提示: 请手动打开 $agentsFile 移除 rust-whizzler-build 相关规则" -ForegroundColor Yellow
    }
}
if (Test-Path $opencodeJson) {
    $jsonContent = Get-Content $opencodeJson -Raw
    if ($jsonContent -match "rust-whizzler-build") {
        Write-Host "  -> 提示: 请手动打开 $opencodeJson 移除 rust-whizzler-build 权限条目" -ForegroundColor Yellow
    }
}

Write-Host "`n=== 卸载完成！请关闭当前终端并重新打开后验证 ===" -ForegroundColor Cyan
