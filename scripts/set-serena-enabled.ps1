param(
    [Parameter(Mandatory = $true)]
    [bool] $Enabled
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$configPath = Join-Path $env:USERPROFILE ".codex\config.toml"
$backupPath = "$configPath.serena-demo.bak"

if (-not (Test-Path $configPath)) {
    throw "未找到 Codex 配置文件：$configPath"
}

if (-not (Test-Path $backupPath)) {
    Copy-Item -LiteralPath $configPath -Destination $backupPath
    Write-Host "已创建配置备份：$backupPath" -ForegroundColor Cyan
}

$text = Get-Content -LiteralPath $configPath -Raw
$sectionPattern = '(?ms)(^\[mcp_servers\.serena\]\r?\n)(.*?)(?=^\[|\z)'
$match = [regex]::Match($text, $sectionPattern)

if (-not $match.Success) {
    throw "未在配置中找到 [mcp_servers.serena]：$configPath"
}

$header = $match.Groups[1].Value
$body = $match.Groups[2].Value

if ($body -match '(?m)^enabled\s*=') {
    $body = [regex]::Replace($body, '(?m)^enabled\s*=.*$', "enabled = $($Enabled.ToString().ToLowerInvariant())")
} else {
    $body = "enabled = $($Enabled.ToString().ToLowerInvariant())`r`n$body"
}

$updatedSection = $header + $body
$updated = $text.Substring(0, $match.Index) + $updatedSection + $text.Substring($match.Index + $match.Length)

Set-Content -LiteralPath $configPath -Value $updated -Encoding UTF8

Write-Host "已将 Serena enabled 设置为 $Enabled：$configPath" -ForegroundColor Green
Write-Host "请重启 Codex，或打开新的 Codex 会话，让 MCP 配置生效。" -ForegroundColor Yellow
