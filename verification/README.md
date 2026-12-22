# 有限域契约验证

- 实现提交 `56e76e62b680a43344a71136992e47360d8cc911`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为RFC 5545 iCalendar VEVENT 日程解析，校验 BEGIN/END:VEVENT、UID、DTSTART/DTEND 整数时间戳顺序 (DTEND >= DTSTART) 与 SUMMARY。
- [独立判据及枚举](model.k) 生成 26 个观察值，期望为真的有 6 个，为假的有 20 个。
- 输入边界为覆盖闭合标记、缺失 UID、DTEND < DTSTART 倒置时间与合法日程共 24 组样本。
- 契约文件 SHA-256 为 `3998c367f63b4e45a7465fb1d66270777e047eac599a9a1785ee455f2b1f76e7`。

## 结果

```text
states: 51 generated, 26 distinct, 0 left on queue, depth 2
actions (times enabled): Done=25 Evaluate=25
VERDICT: PASS
states: 53 generated, 27 distinct, 0 left on queue, depth 2
actions (times enabled): Done=26 Evaluate=26
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if dtend < dtstart {` 改为 `if dtend < dtstart - 9999999 {` 后，第 18 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
