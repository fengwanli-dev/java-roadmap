# W1 实验笔记（自己填，别抄）

> 这份不是教材，是**空表格**。每个实验做完，把实测数字填进空格里。
> 面试被问「你做过索引优化吗」，你能掏出这张表，比背八股强十倍。

## 实验 1 · 加索引前后对比

**目标**：让 Q1（`WHERE status = 1 ORDER BY price DESC`）走索引，量出差别。

| 项 | 加索引前 | 加索引后 |
| --- | --- | --- |
| 数据量（行） | | |
| 耗时（ms） | | |
| `EXPLAIN` 的 type | | |
| `EXPLAIN` 的 key | | |
| `EXPLAIN` 的 Extra | | |

实测命令模板：

```sql
USE seckill_demo;

-- 先造数据，几千行太少，看不出差别。这条会插 5 万行，耗时约 1–2 秒
INSERT INTO ticket (title, price, stock, status, start_time)
SELECT CONCAT('压测票', @n := @n + 1), FLOOR(RAND() * 900) + 10, FLOOR(RAND() * 500), FLOOR(RAND() * 2), NOW()
FROM (SELECT @n := 0) init, information_schema.COLUMNS a, information_schema.COLUMNS b
LIMIT 50000;

-- 前后各跑一次，看 EXPLAIN + 计时
EXPLAIN SELECT id, title, price FROM ticket WHERE status = 1 ORDER BY price DESC;

-- 建索引后再看一次
CREATE INDEX idx_status_price ON ticket (status, price);
EXPLAIN SELECT id, title, price FROM ticket WHERE status = 1 ORDER BY price DESC;
```

**应该看到的变化**（5 万行数据下的实测结果，你对一下）：

| | 加索引前 | 加索引后 |
| --- | --- | --- |
| type | `ALL`（全表扫） | `ref` |
| key | `NULL` | `idx_status_price` |
| Extra | `Using where; Using filesort` | `Backward index scan` |

> 关键在 `Using filesort` 消失了：索引同时承担了「按 status 过滤」和「按 price 排序」两件事，
> 数据库不再需要把 2.5 万行捞出来再排序 —— 这就是联合索引 `(status, price)` 的最左前缀设计。

结论（自己写，一句话）：

>

## 实验 2 · 隔离级别：不可重复读

**目标**：两个会话，同一个事务里读两次，中间被另一个会话改掉，看到不同结果。

前置：`SELECT @@transaction_isolation;` 记下默认级别（MySQL 8 默认应该是 REPEATABLE-READ）。

| 时刻 | 会话 A | 会话 B | 观察到的现象 |
| --- | --- | --- | --- |
| T1 | `START TRANSACTION;` | | |
| T2 | `SELECT stock FROM ticket WHERE id = 1;` | | |
| T3 | | `UPDATE ticket SET stock = stock - 1 WHERE id = 1; COMMIT;` | |
| T4 | `SELECT stock FROM ticket WHERE id = 1;` | | ← **这里填：和 T2 一样吗？** |
| T5 | `COMMIT;` | | |

- 在 REPEATABLE-READ 下 T4 读到的是： ____________（填数字）
- 把隔离级别改成 `READ-COMMITTED` 重做一次，T4 读到的是： ____________
- 结论： ____________

## 实验 3 · 深分页优化

**目标**：10 万行数据，把 `LIMIT 100000, 10` 优化到毫秒级。

| 写法 | SQL | 耗时（ms） |
| --- | --- | --- |
| 朴素分页 | `SELECT * FROM orders ORDER BY id LIMIT 100000, 10;` | |
| 延迟关联 | `SELECT o.* FROM orders o JOIN (SELECT id FROM orders ORDER BY id LIMIT 100000, 10) t ON o.id = t.id;` | |
| 游标分页 | `SELECT * FROM orders WHERE id > ? ORDER BY id LIMIT 10;` | |

为什么朴素分页慢？（提示：`offset` 是丢弃，不是跳过）

>

为什么延迟关联能快？（提示：回表发生在什么时候）

>

为什么游标分页最快，但它有什么使用限制？

>

## 踩坑记录

| 现象 | 原因 | 怎么修的 |
| --- | --- | --- |
| | | |
| | | |
| | | |
## 2026-12-02 本机实跑验证

- 环境：MySQL 8.0.28（免安装 ZIP，E:\mysql，端口 3306，utf8mb4）
- `schema.sql` 整份执行通过：seckill_demo 库 + user / ticket / orders / stock_log 四表
- 种子数据行数：user 5、ticket 6、orders 12
- 结论：11-28 写的 DDL 在 8.0.28 上语法与约束全部成立，无需修改