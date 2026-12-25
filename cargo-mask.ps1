# 1. 确定路径（兼容自定义 CARGO_HOME）
$whizzlerBin = Join-Path $HOME ".whizzler\bin"
$cargoHome   = if ($env:CARGO_HOME) { $env:CARGO_HOME } else { Join-Path $HOME ".cargo" }
$realCargo   = Join-Path $cargoHome "bin\cargo.exe"

New-Item -ItemType Directory -Force -Path $whizzlerBin | Out-Null

# 2. 生成防递归、可自动回退的 cargo.cmd 包装脚本
$wrapperPath = Join-Path $whizzlerBin "cargo.cmd"
$wrapperContent = @"
@echo off
setlocal

if "%WHIZZLER_IN_WRAPPER%"=="1" (
    "$realCargo" %*
    exit /b %ERRORLEVEL%
)

if exist "$whizzlerBin\whizzler.exe" (
    set WHIZZLER_IN_WRAPPER=1
    "$whizzlerBin\whizzler.exe" %*
    exit /b %ERRORLEVEL%
)

"$realCargo" %*
exit /b %ERRORLEVEL%
"@
Set-Content -Path $wrapperPath -Value $wrapperContent -Encoding ASCII
Write-Host "[1/3] 已生成包装脚本: $wrapperPath" -ForegroundColor Green

# 3. 读取并重新排序用户级 Path（将 .whizzler\bin 置于最前）
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
$pathItems = if ($userPath) { $userPath -split ';' | Where-Object { $_.Trim() -ne "" } } else { @() }

# 过滤掉旧的 .whizzler\bin 条目（忽略大小写与末尾斜杠），避免重复
$normalizedTarget = $whizzlerBin.TrimEnd('\').ToLower()
$filteredItems = $pathItems | Where-Object {
    $expanded = [Environment]::ExpandEnvironmentVariables($_).TrimEnd('\').ToLower()
    $expanded -ne $normalizedTarget
}

# 拼接新 Path 并永久保存到用户环境变量
$newPathItems = @($whizzlerBin) + $filteredItems
$newUserPath = $newPathItems -join ';'
[Environment]::SetEnvironmentVariable("Path", $newUserPath, "User")

# 同步刷新当前终端会话的 Path
$env:Path = "$whizzlerBin;" + (($env:Path -split ';' | Where-Object {
    $_.Trim() -ne "" -and $_.TrimEnd('\').ToLower() -ne $normalizedTarget
}) -join ';')

Write-Host "[2/3] 已将 $whizzlerBin 置顶至用户 Path 环境变量首位" -ForegroundColor Green

# 4. 验证解析优先级
Write-Host "[3/3] 当前终端 cargo 解析顺序验证（第一行应为 cargo.cmd）：" -ForegroundColor Cyan
where.exe cargo
