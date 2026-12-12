# k-ipc-namedpipe

K1102 · 命名管道 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

两条预建 POSIX FIFO 双向传输，16 位序号、32 位大端长度、单帧最多 1 MiB。每次打开只传一帧，以写端关闭分隔。端到端仅用 mkfifo 创建夹具，两个 K 进程交换空帧、内嵌零字节、128 KiB 和截断帧。调用者须提供可信且已存在的 FIFO，写操作使用 append_file，不检查文件类型。打开等待对端，无超时，不覆盖无对端打开、多写者和 Windows。

## 使用与验证

在消费项目运行 `k add kense-labs/k-ipc-namedpipe` 和 `k lock`，然后在源码中使用 `import ipc_namedpipe;`。

[实现](ipc_namedpipe.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

固定序号 256 对预期 255–257，输入长度 0–9 和声明长度 0–4。独立比较成功时完整输出、截断和乱序时原有输出保留。进程退出与读取句柄回收仅在端到端及作用域检查覆盖。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
