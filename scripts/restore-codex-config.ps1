$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$configPath = Join-Path $env:USERPROFILE ".codex\config.toml"
$backupPath = "$configPath.serena-demo.bak"

if (-not (Test-Path $backupPath)) {
    throw "未找到配置备份：$backupPath"
}

Copy-Item -LiteralPath $backupPath -Destination $configPath -Force
Write-Host "已从备份恢复 Codex 配置：$backupPath" -ForegroundColor Green
Write-Host "请重启 Codex，或打开新的 Codex 会话，让 MCP 配置生效。" -ForegroundColor Yellow
