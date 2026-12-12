# k-mem-arena

K1001 · 区域分配器 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

固定 4096 字节以内的纯 K 区域，64 层后进先出分配，按相对偏移对齐，归还时清零并收回填充，记录峰值。调用方提供不复用的正整数区域标识。世代号失效后拒绝访问。无外部指针，不保证物理地址对齐。

## 使用与验证

在消费项目运行 `k add kense-labs/k-mem-arena` 和 `k lock`，然后在源码中使用 `import mem_arena;`。

[实现](mem_arena.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

容量 8，初始占用 0 至 8，六种对齐，申请 0 至 9 字节，共 540 项。独立逐字节求合法起点，检查峰值、回收和重复归还，失败保持原输出。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
