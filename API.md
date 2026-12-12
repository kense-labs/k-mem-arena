# 区域分配器接口草案

建议导入名为 `mem_arena`。以下为讨论用伪签名，未承诺 K ABI。

```text
alloc_region(input, options) -> Result
arena_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 内存布局和分配序列，首个夹具使用「为区域分配器构造最小有效内存布局和分配序列，调用 alloc_region。对照组覆盖零长度、非对齐长度与池耗尽」 |
| 成功 | 返回有效范围及用量，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。重复归还需报告错误 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
