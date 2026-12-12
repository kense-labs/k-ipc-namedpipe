# 命名管道接口草案

建议导入名为 `ipc_namedpipe`。以下为讨论用伪签名，未承诺 K ABI。

```text
open_named(input, options) -> Result
namedpipe_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 端点与消息序列，首个夹具使用「为命名管道构造最小有效端点与消息序列，调用 open_named。对照组覆盖本地双端交换空消息和大消息」 |
| 成功 | 返回收发状态，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。对端消失后结束等待并关闭句柄 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
