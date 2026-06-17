namespace Demo.App.Models;

public sealed record Order(string Id, decimal Amount, string CustomerTier);
