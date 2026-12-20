# k-mem-arena

K1001 · 区域分配器 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

固定 4096 字节以内的纯 K 区域，64 层后进先出分配，按相对偏移对齐，归还时清零并收回填充，记录峰值。调用方提供不复用的正整数区域标识。世代号失效后拒绝访问。无外部指针，不保证物理地址对齐。

## 架构与安装

公开接口与实现位于 [`mem_arena.k`](mem_arena.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import mem_arena;`：

```sh
k add kense-labs/k-mem-arena --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](mem_arena.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：容量 8，初始占用 0 至 8，六种对齐，申请 0 至 9 字节，共 540 项。独立逐字节求合法起点，检查峰值、回收和重复归还，失败保持原输出。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
