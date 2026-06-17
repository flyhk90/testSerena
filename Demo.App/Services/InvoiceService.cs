using Demo.App.Models;

namespace Demo.App.Services;

public sealed class InvoiceService
{
    public string CreateInvoice(Order order)
    {
        return $"INV-{order.Id}-{order.Amount:0.00}";
    }
}
