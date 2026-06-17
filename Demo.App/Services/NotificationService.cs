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
