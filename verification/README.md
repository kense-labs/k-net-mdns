# 有限域契约验证

- 实现提交 `ae44a410192fc0f34b6f8ef20d2a1886e25db6d0`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为mDNS/DNS-SD 局域网服务发现记录解析（.local 域与 _tcp/_udp 服务校验、过期过滤及端口边界）。
- [独立判据及枚举](model.k) 生成 45 个观察值，期望为真的有 2 个，为假的有 43 个。
- 输入边界为服务类型匹配、.local 域校验、端口 0..65536 与 TTL 过期/有效时间组合。
- 契约文件 SHA-256 为 `05b098233a15a5abd41f9857ec96be26c844503e3817d3abd95d7fb770fad8ce`。

## 结果

```text
states: 89 generated, 45 distinct, 0 left on queue, depth 2
actions (times enabled): Done=44 Evaluate=44
VERDICT: PASS
states: 91 generated, 46 distinct, 0 left on queue, depth 2
actions (times enabled): Done=45 Evaluate=45
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `port < 1 || port > 65535` 改为 `port < 0 || port > 65535` 后，第 18 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
