# 有限域契约验证

- 实现提交 `ed7642615baa803d19c3536569d68f66189ed39c`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为JSON 敏感字段遮蔽，将命中敏感键（password/token/secret）的字符串或标量值替换为 "***"，保持其余字段和合法 JSON 结构完整。
- [独立判据及枚举](model.k) 生成 16 个观察值，期望为真的有 8 个，为假的有 8 个。
- 输入边界为覆盖敏感键/普通键组合、是否含尾随非法字符与空对象共 32 组样本。
- 契约文件 SHA-256 为 `9bfbea861d522d7d00e0de54b4105a264ef2d0b5e3fd6efd5207e5a0d3a5c2c1`。

## 结果

```text
states: 31 generated, 16 distinct, 0 left on queue, depth 2
actions (times enabled): Done=15 Evaluate=15
VERDICT: PASS
states: 33 generated, 17 distinct, 0 left on queue, depth 2
actions (times enabled): Done=16 Evaluate=16
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if sensitive {` 改为 `if sensitive && false {` 后，第 5 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
