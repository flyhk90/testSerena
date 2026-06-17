$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8
Set-Location (Split-Path -Parent $PSScriptRoot)

Write-Output "普通文本搜索 SubmitOrder 的结果："
if (Get-Command rg -ErrorAction SilentlyContinue) {
    rg "SubmitOrder" . --glob "!**/bin/**" --glob "!**/obj/**" --glob "!**/.serena/**" --glob "!scripts/reset-demo-code.ps1"
} else {
    Write-Output "未检测到 rg，改用 PowerShell Select-String 搜索："
    Get-ChildItem -Recurse -File |
        Where-Object {
            $_.FullName -notmatch '\\bin\\' -and
            $_.FullName -notmatch '\\obj\\' -and
            $_.FullName -notmatch '\\.serena\\' -and
            $_.Name -ne 'reset-demo-code.ps1'
        } |
        Select-String -Pattern "SubmitOrder" |
        ForEach-Object {
            ".\$($_.Path.Substring($PWD.Path.Length + 1)):$($_.LineNumber):$($_.Line.Trim())"
        }
}

Write-Output ""
Write-Output "构建并运行检查："
dotnet run --project .\Demo.Tests\Demo.Tests.csproj
