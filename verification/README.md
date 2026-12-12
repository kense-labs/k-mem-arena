# 有限域契约验证

- 实现提交 `74ef5bafd1965b67229179aa5801fae4e0ccc667`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为固定 4096 字节以内的纯 K 区域，64 层后进先出分配，按相对偏移对齐，归还时清零并收回填充，记录峰值。调用方提供不复用的正整数区域标识。世代号失效后拒绝访问。无外部指针，不保证物理地址对齐。
- [独立判据及枚举](model.k) 生成 540 个观察值，期望为真的有 100 个，为假的有 440 个。
- 输入边界为容量 8，初始占用 0 至 8，六种对齐，申请 0 至 9 字节，共 540 项。独立逐字节求合法起点，检查峰值、回收和重复归还，失败保持原输出。
- 契约文件 SHA-256 为 `2fd123bdabad6b02b265f6d96a5683660eca7389e1b9be2e1c87133c74db54de`。

## 结果

```text
states: 1079 generated, 540 distinct, 0 left on queue, depth 2
actions (times enabled): Done=539 Evaluate=539
VERDICT: PASS
states: 1081 generated, 541 distinct, 0 left on queue, depth 2
actions (times enabled): Done=540 Evaluate=540
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if n > a.cap - start` 改为 `if n + 0 > a.cap - start + 1` 后，第 19 号观察值出现反例。预期 0，实际 1，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
