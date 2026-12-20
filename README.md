# k-json-mask

K0235 · 字段遮蔽 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

JSON 敏感字段遮蔽，将命中敏感键（password/token/secret）的字符串或标量值替换为 "***"，保持其余字段和合法 JSON 结构完整。

## 架构与安装

根门面 [`json_mask.k`](json_mask.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import json_mask;`：

```sh
k add kense-labs/k-json-mask --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](json_mask.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖敏感键/普通键组合、是否含尾随非法字符与空对象共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
