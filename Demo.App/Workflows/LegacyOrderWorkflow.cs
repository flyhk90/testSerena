using Demo.App.Models;

namespace Demo.App.Workflows;

public sealed class LegacyOrderWorkflow
{
    public OrderResult SubmitOrder(Order order)
    {
        return OrderResult.Rejected(order.Id, "旧版提交流程已停用");
    }
}
