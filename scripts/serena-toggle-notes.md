# Serena 启用/禁用演示说明

Codex 当前的 MCP 配置在：

```text
C:\Users\flyhk90\.codex\config.toml
```

Serena 配置段：

```toml
[mcp_servers.serena]
type = "stdio"
command = "C:/Users/flyhk90/.local/bin/serena.exe"
args = ["start-mcp-server", "--context", "codex", "--enable-web-dashboard", "false"]
startup_timeout_sec = 120
```

## 禁用 Serena

推荐使用脚本：

```powershell
.\scripts\set-serena-enabled.ps1 -Enabled:$false
```

它会备份当前配置到：

```text
C:\Users\flyhk90\.codex\config.toml.serena-demo.bak
```

手动方式是在 `[mcp_servers.serena]` 下加：

```toml
enabled = false
```

然后重启 Codex 或开启新会话。

## 启用 Serena

推荐使用脚本：

```powershell
.\scripts\set-serena-enabled.ps1 -Enabled:$true
```

删除这一行或改成：

```toml
enabled = true
```

然后重启 Codex 或开启新会话。

## 还原配置

```powershell
.\scripts\restore-codex-config.ps1
```

## 对比点

禁用 Serena 时：

- Codex 通常会运行 `rg "SubmitOrder"`。
- 结果会混入真实目标、无关同名方法、字符串和说明文档。
- 需要逐个打开文件判断。

启用 Serena 时：

- Codex 可以使用 `find_symbol` 定位 `OrderWorkflow/SubmitOrder`。
- 可以用 `find_referencing_symbols` 观察调用关系。
- 可以用 `replace_symbol_body` 或符号边界附近的替换，降低误改范围。
