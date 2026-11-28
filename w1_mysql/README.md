# w1_mysql · MySQL 8 练习

## 目标

12/01 一天把 MySQL 打通：建库建表、能写 20 条查询、看得懂 `EXPLAIN`。
**验收标准：20 题自己写出来 18 题以上，答案在 `answers.sql` 里对。**

## 怎么跑

1. 先装 MySQL 8（图形安装包，端口 3306，设好 root 密码）
2. IDEA 里打开 `数据库` 工具窗口（右侧边栏）→ `+` → `数据源` → `MySQL`
   - Host `localhost`，Port `3306`，User `root`，密码填你设的
   - 首次会提示下载驱动，点下载
3. 右键 `schema.sql` → `运行`（或 `Ctrl+Enter` 选中执行）
4. 打开 `practice.sql`，一题一题写，写一题跑一题

## 文件

| 文件 | 内容 |
| --- | --- |
| `schema.sql` | 4 张表 + 种子数据（用户 / 票 / 订单 / 库存流水） |
| `practice.sql` | 20 道题，自己写 |
| `answers.sql` | 参考答案，**先写完再看** |

## 为什么用这个业务

这就是 1 月要做的票务秒杀系统的表结构。现在练熟，到时候直接拿来用，不用重新设计。

## 验收

- [ ] `schema.sql` 跑通，4 张表都有数据
- [ ] 20 题写完，自己的答案和 `answers.sql` 结果一致
- [ ] 能说出 `idx_ticket_status` 这个联合索引为什么把 `ticket_id` 放前面
- [ ] 第 20 题能亲手复现超卖（库存变负数）

## 关于正确性

**已在真实 MySQL 上跑通。** 验证环境：MySQL Community Server 8.4.0（Windows，utf8mb4）。

| 检查项 | 结果 |
|---|---|
| `schema.sql` 整份执行 | ✅ 成功，4 张表建好 |
| 种子数据行数 | ✅ `user` 5 / `ticket` 6 / `orders` 12 / `stock_log` 6 |
| 中文写入与读回 | ✅ UTF-8 正常（`SELECT HEX(LEFT(title,1))` = `E6A0A1`「校」） |
| `answers.sql` 全部 20 题 | ✅ 无一条报错，结果符合预期 |
| Q19 的 EXPLAIN | ✅ `type=ref` `key=idx_status_price` `Extra=Backward index scan`，没有 `Using filesort` |

几个可以直接对答案的结果（你可以拿它验收自己）：

- Q6 用户数 = **5**；Q7 状态 0/1/2 = **3 / 7 / 2**
- Q10 已支付平均金额 = **284.00**
- Q11 销量 Top3 = **票 2（5 件）、票 1（3 件）、票 4（3 件）**
- Q12 从没被下过单的票 = **id 6「校园音乐节·早鸟」**（这是整题的关键，答错说明 LEFT JOIN 理解反了）
- Q16 待支付超 15 分钟的单 = **订单 3、7、9**

注意：`schema.sql` 开头是 `DROP DATABASE IF EXISTS seckill_demo`，**别在有数据的库上跑**。


