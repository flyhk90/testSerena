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
