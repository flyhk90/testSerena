$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

dotnet build-server shutdown | Out-Null

function Write-Utf8NoBom {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path,
        [Parameter(Mandatory = $true)]
        [string] $Content
    )

    $fullPath = Join-Path $root $Path
    $directory = Split-Path -Parent $fullPath
    if (-not (Test-Path $directory)) {
        New-Item -ItemType Directory -Force -Path $directory | Out-Null
    }

    $encoding = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($fullPath, $Content.TrimStart("`r", "`n") + "`r`n", $encoding)
}

Write-Utf8NoBom "Demo.App\Models\Order.cs" @'
namespace Demo.App.Models;

public sealed record Order(string Id, decimal Amount, string CustomerTier);
'@

Write-Utf8NoBom "Demo.App\Services\InvoiceService.cs" @'
using Demo.App.Models;

namespace Demo.App.Services;

public sealed class InvoiceService
{
    public string CreateInvoice(Order order)
    {
        return $"INV-{order.Id}-{order.Amount:0.00}";
    }
}
'@

Write-Utf8NoBom "Demo.App\Services\NotificationService.cs" @'
using Demo.App.Models;

namespace Demo.App.Services;

public sealed class NotificationService
{
    public string SendSubmitted(Order order)
    {
        return $"已发送订单提交通知:{order.Id}";
    }

    public string SubmitOrder(string message)
    {
        return $"仅通知模块使用:{message}";
    }
}
'@

Write-Utf8NoBom "Demo.App\Workflows\OrderWorkflow.cs" @'
using Demo.App.Models;
using Demo.App.Services;

namespace Demo.App.Workflows;

public sealed class OrderWorkflow
{
    private readonly InvoiceService _invoiceService;
    private readonly NotificationService _notificationService;

    public OrderWorkflow(InvoiceService invoiceService, NotificationService notificationService)
    {
        _invoiceService = invoiceService;
        _notificationService = notificationService;
    }

    public OrderResult SubmitOrder(Order order)
    {
        if (order.Amount <= 0)
        {
            return OrderResult.Rejected(order.Id, "订单金额必须大于 0");
        }

        var invoiceId = _invoiceService.CreateInvoice(order);
        var notificationId = _notificationService.SendSubmitted(order);

        return OrderResult.Accepted(order.Id, invoiceId, notificationId);
    }
}
'@

Write-Utf8NoBom "Demo.App\Workflows\LegacyOrderWorkflow.cs" @'
using Demo.App.Models;

namespace Demo.App.Workflows;

public sealed class LegacyOrderWorkflow
{
    public OrderResult SubmitOrder(Order order)
    {
        return OrderResult.Rejected(order.Id, "旧版提交流程已停用");
    }
}
'@

Write-Utf8NoBom "Demo.App\Workflows\OrderResult.cs" @'
namespace Demo.App.Workflows;

public sealed record OrderResult(
    string OrderId,
    bool IsAccepted,
    string? InvoiceId,
    string? NotificationId,
    string Message)
{
    public static OrderResult Accepted(string orderId, string invoiceId, string notificationId)
    {
        return new OrderResult(orderId, true, invoiceId, notificationId, "订单已受理");
    }

    public static OrderResult Rejected(string orderId, string message)
    {
        return new OrderResult(orderId, false, null, null, message);
    }
}
'@

Write-Utf8NoBom "Demo.App\Diagnostics\SearchNoise.cs" @'
namespace Demo.App.Diagnostics;

public static class SearchNoise
{
    public const string CommentLikeText = "诊断模块不应该调用 SubmitOrder。";
    public const string JsonFixture = "{ \"action\": \"SubmitOrder\", \"source\": \"演示夹具\" }";

    public static string Explain()
    {
        return "这些字符串是为了演示普通文本搜索会被 SubmitOrder 干扰。";
    }
}
'@

Write-Utf8NoBom "Demo.Tests\Program.cs" @'
using Demo.App.Models;
using Demo.App.Services;
using Demo.App.Workflows;

var invoiceService = new InvoiceService();
var notificationService = new NotificationService();
var workflow = new OrderWorkflow(invoiceService, notificationService);
var legacyWorkflow = new LegacyOrderWorkflow();

AssertAcceptedOrder(workflow);
AssertRejectedOrder(workflow);
AssertLegacyWorkflowStillDisabled(legacyWorkflow);
AssertNotificationSubmitOrderIsUnrelated(notificationService);

Console.WriteLine("Serena 差异演示：所有检查已通过。");

static void AssertAcceptedOrder(OrderWorkflow workflow)
{
    var order = new Order("A100", 42.5m, "gold");
    var result = workflow.SubmitOrder(order);

    Require(result.IsAccepted, "OrderWorkflow.SubmitOrder 应该受理正数金额订单。");
    Require(result.Message == "订单已受理", "正数订单的成功消息不符合预期。");
    Require(result.InvoiceId == "INV-A100-42.50", "受理成功的订单应该创建发票。");
    Require(result.NotificationId == "已发送订单提交通知:A100", "受理成功的订单应该发送提交通知。");
}

static void AssertRejectedOrder(OrderWorkflow workflow)
{
    var order = new Order("B200", 0m, "silver");
    var result = workflow.SubmitOrder(order);

    Require(!result.IsAccepted, "OrderWorkflow.SubmitOrder 应该拒绝金额为 0 的订单。");
    Require(result.Message == "订单金额必须大于 0", "拒绝订单的提示信息被意外修改。");
}

static void AssertLegacyWorkflowStillDisabled(LegacyOrderWorkflow workflow)
{
    var result = workflow.SubmitOrder(new Order("L300", 10m, "bronze"));

    Require(!result.IsAccepted, "旧版提交流程应该保持停用。");
    Require(result.Message == "旧版提交流程已停用", "旧版流程的提示信息被意外修改。");
}

static void AssertNotificationSubmitOrderIsUnrelated(NotificationService notificationService)
{
    var result = notificationService.SubmitOrder("ping");

    Require(result == "仅通知模块使用:ping", "NotificationService.SubmitOrder 是干扰项，不应该被修改。");
}

static void Require(bool condition, string message)
{
    if (!condition)
    {
        throw new InvalidOperationException(message);
    }
}
'@

dotnet run --project .\Demo.Tests\Demo.Tests.csproj
Write-Output "演示代码已还原到初始中文版本。"
