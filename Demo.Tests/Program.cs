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
