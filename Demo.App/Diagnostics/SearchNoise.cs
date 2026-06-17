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
