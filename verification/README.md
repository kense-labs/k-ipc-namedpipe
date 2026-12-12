# 有限域契约验证

- 实现提交 `067be46f62e2f68bc32e845a53a74fac343a40bf`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为两条预建 POSIX FIFO 双向传输，16 位序号、32 位大端长度、单帧最多 1 MiB。每次打开只传一帧，以写端关闭分隔。端到端仅用 mkfifo 创建夹具，两个 K 进程交换空帧、内嵌零字节、128 KiB 和截断帧。调用者须提供可信且已存在的 FIFO，写操作使用 append_file，不检查文件类型。打开等待对端，无超时，不覆盖无对端打开、多写者和 Windows。
- [独立判据及枚举](model.k) 生成 150 个观察值，期望为真的有 4 个，为假的有 146 个。
- 输入边界为固定序号 256 对预期 255–257，输入长度 0–9 和声明长度 0–4。独立比较成功时完整输出、截断和乱序时原有输出保留。进程退出与读取句柄回收仅在端到端及作用域检查覆盖。
- 契约文件 SHA-256 为 `20f11b5d3f451ef9d0ddeb29e2700f4c12a91649684532119a6e67e2efd1f75b`。

## 结果

```text
states: 299 generated, 150 distinct, 0 left on queue, depth 2
actions (times enabled): Done=149 Evaluate=149
VERDICT: PASS
states: 301 generated, 151 distinct, 0 left on queue, depth 2
actions (times enabled): Done=150 Evaluate=150
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if n != frame.len - 6` 改为 `if n < frame.len - 6` 后，第 81 号观察值出现反例。预期 0，实际 1，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
