# 有限域契约验证

- 实现提交 `e6824e94832ff1a98fd8d8c5176e64998fa36515`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 9309 robots.txt 规则匹配：按 User-Agent 专有组优先、最长路径前缀优先及同长 Allow 优先于 Disallow。
- [独立判据及枚举](model.k) 生成 15 个观察值，期望为真的有 8 个，为假的有 7 个。
- 输入边界为精确 Agent 与通配 * 组、Allow/Disallow 最长前缀胜出、同长冲突与非法路径组合。
- 契约文件 SHA-256 为 `0952391d06eea3cb715aff3c2d8fd0fb78da93d1a046bdb181559a2a31470348`。

## 结果

```text
states: 29 generated, 15 distinct, 0 left on queue, depth 2
actions (times enabled): Done=14 Evaluate=14
VERDICT: PASS
states: 31 generated, 16 distinct, 0 left on queue, depth 2
actions (times enabled): Done=15 Evaluate=15
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `rule_len >= best_len` 改为 `rule_len > best_len` 后，第 3 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
