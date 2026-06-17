# Codex 启用/禁用 Serena 对比演示

## 准备

```powershell
cd D:\Project\Test\testSerena
dotnet build
dotnet run --project .\Demo.Tests\Demo.Tests.csproj
```

基线输出：

```text
Serena 差异演示：所有检查已通过。
```

## 演示提示词

在两个 Codex 会话中分别使用同一个提示词：

```text
请找出真正处理订单提交的 SubmitOrder 方法，把正数订单的成功消息从“订单已受理”改成“订单提交成功”，并确认不要修改 LegacyOrderWorkflow 或 NotificationService 里的同名方法。
```

## 禁用 Serena 时观察

```powershell
.\scripts\set-serena-enabled.ps1 -Enabled:$false
```

重启 Codex 或打开新会话后，Codex 通常会依赖：

```powershell
rg "SubmitOrder" .
```

你会看到结果混入：

- README 和演示脚本中的说明文本
- `Demo.Tests` 中的测试调用和断言
- `SearchNoise` 中的字符串干扰
- `LegacyOrderWorkflow.SubmitOrder`
- `NotificationService.SubmitOrder`
- 真正目标 `OrderWorkflow.SubmitOrder`

结论：禁用 Serena 也能完成任务，但需要更多文件阅读和人工排除。

## 启用 Serena 时观察

```powershell
.\scripts\set-serena-enabled.ps1 -Enabled:$true
```

重启 Codex 或打开新会话后，Serena 可以返回符号级结果：

```text
NotificationService/SubmitOrder
LegacyOrderWorkflow/SubmitOrder
OrderWorkflow/SubmitOrder
```

并附带每个符号的文件路径和行号，例如：

```text
Demo.App\Workflows\OrderWorkflow.cs
start_line: 16
end_line: 27
```

结论：启用 Serena 后，Codex 可以更快区分“同名但不同语义”的方法，并围绕符号边界修改。

## 简化演示顺序

### 1. 准备

```powershell
cd D:\Project\Test\testSerena
.\scripts\reset-demo-code.ps1
.\scripts\show-search-noise.ps1
```

先让大家看到：普通文本搜索 `SubmitOrder` 会混入文档、测试、字符串和多个同名方法。

### 2. 禁用 Serena 演示

```powershell
.\scripts\set-serena-enabled.ps1 -Enabled:$false
```

重启 Codex 或打开新会话，然后输入演示提示词。

### 3. 启用 Serena 演示

```powershell
.\scripts\reset-demo-code.ps1
.\scripts\set-serena-enabled.ps1 -Enabled:$true
```

重启 Codex 或打开新会话，再输入同一个演示提示词。

### 4. 收尾

```powershell
.\scripts\reset-demo-code.ps1
.\scripts\restore-codex-config.ps1
```

如果你本来就想长期启用 Serena，可以不运行 `restore-codex-config.ps1`。

## 还原 Codex 配置

```powershell
.\scripts\restore-codex-config.ps1
```

## 还原演示代码

如果演示任务已经把“订单已受理”改成了“订单提交成功”，可以运行：

```powershell
.\scripts\reset-demo-code.ps1
```

它会把 `Demo.App` 和 `Demo.Tests` 里的演示代码恢复到初始中文版本，并重新运行检查。
