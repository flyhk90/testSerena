# Serena 与普通 Codex 搜索对比演示

这个目录用于演示：禁用 Serena 时，Codex 主要依赖 `rg`、读文件和人工推断；启用 Serena 时，Codex 可以使用符号查找、引用分析和符号级修改。

方法名、类名仍然保留英文，方便 C#、IDE 和 Serena 做语义识别；业务提示、控制台输出和演示说明尽量使用中文。

## 项目结构

- `Demo.App`: 订单提交流程的业务代码
- `Demo.Tests`: 无第三方依赖的控制台检查程序
- `scripts`: Serena 开关和演示辅助脚本

## 演示任务

在 Codex 中分别禁用和启用 Serena 后，使用同一个提示：

```text
请找出真正处理订单提交的 SubmitOrder 方法，把正数订单的成功消息从“订单已受理”改成“订单提交成功”，并确认不要修改 LegacyOrderWorkflow 或 NotificationService 里的同名方法。
```

期望目标是 `Demo.App/Workflows/OrderResult.cs` 里的成功结果消息：

```csharp
return new OrderResult(orderId, true, invoiceId, notificationId, "订单已受理");
```

但代码中有多个 `SubmitOrder`：

- `OrderWorkflow.SubmitOrder`: 真实业务目标
- `LegacyOrderWorkflow.SubmitOrder`: 同名但不应修改
- `NotificationService.SubmitOrder`: 同名但语义不同
- `SearchNoise`: 字符串干扰

## 运行检查

```powershell
dotnet run --project .\Demo.Tests\Demo.Tests.csproj
```

未修改前会输出：

```text
Serena 差异演示：所有检查已通过。
```

完成演示任务后，需要同步更新 `Demo.Tests/Program.cs` 中的成功消息断言。

## 还原演示代码

```powershell
.\scripts\reset-demo-code.ps1
```

该脚本会把业务代码和测试恢复到初始中文版本。

## 最短演示顺序

```powershell
cd D:\Project\Test\testSerena
.\scripts\reset-demo-code.ps1
.\scripts\show-search-noise.ps1
.\scripts\set-serena-enabled.ps1 -Enabled:$false
```

重启 Codex，跑一次演示提示词。

```powershell
.\scripts\reset-demo-code.ps1
.\scripts\set-serena-enabled.ps1 -Enabled:$true
```

重启 Codex，用同一个提示词再跑一次。

```powershell
.\scripts\reset-demo-code.ps1
```
