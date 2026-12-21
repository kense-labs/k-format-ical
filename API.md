# 日程交换接口草案

建议导入名为 `format_ical`。以下为讨论用伪签名，未承诺 K ABI。

```text
read_calendar(src, out) -> i64
write_event(ev, out) -> i64
count_events(src) -> i64
events_overlap(a, b) -> bool
ical_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 交换记录与编码设置，首个夹具使用「为日程交换构造最小有效交换记录与编码设置，调用 read_calendar。对照组覆盖空列、特殊字符及混合换行」 |
| 成功 | 返回规范字段或编码文本，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。畸形字段返回行列信息 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
