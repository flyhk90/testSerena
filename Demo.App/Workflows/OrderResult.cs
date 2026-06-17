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
