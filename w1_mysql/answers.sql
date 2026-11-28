-- w1_mysql · 参考答案
-- 用法：自己写完 20 题再看。每题上面一行 `-- Qn` 对应题目编号。
-- 说明：下面给的是「能跑通、结果是想要的」写法，不是唯一写法。

USE seckill_demo;

-- Q1 在售的票，按价格降序
SELECT id, title, price
FROM ticket
WHERE status = 1
ORDER BY price DESC;

-- Q2 库存为 0 的票
SELECT id, title, stock
FROM ticket
WHERE stock = 0;

-- Q3 价格 100 ~ 500（BETWEEN 是闭区间，含两端）
SELECT id, title, price
FROM ticket
WHERE price BETWEEN 100 AND 500
ORDER BY price;

-- Q4 票名包含「演唱会」
SELECT id, title
FROM ticket
WHERE title LIKE '%演唱会%';

-- Q5 最便宜的 3 张（ORDER BY + LIMIT）
SELECT id, title, price
FROM ticket
ORDER BY price
LIMIT 3;

-- Q6 用户总数
SELECT COUNT(*) AS user_cnt
FROM `user`;

-- Q7 每种订单状态的单数
SELECT status, COUNT(*) AS cnt
FROM orders
GROUP BY status
ORDER BY status;

-- Q8 每个用户的订单总金额（没下单的用户也要有）
-- 关键点：从 user 出发 LEFT JOIN，用 IFNULL 把 NULL 兜成 0
-- 如果反过来从 orders 出发，没下单的用户会直接消失
SELECT u.id,
       u.username,
       IFNULL(SUM(o.amount), 0) AS total_amount
FROM `user` u
LEFT JOIN orders o ON o.user_id = u.id
GROUP BY u.id, u.username
ORDER BY total_amount DESC;

-- Q9 下单次数 > 1 的用户（HAVING 是对分组后的结果过滤）
SELECT user_id, COUNT(*) AS cnt
FROM orders
GROUP BY user_id
HAVING COUNT(*) > 1
ORDER BY cnt DESC;

-- Q10 已支付订单的平均金额
SELECT ROUND(AVG(amount), 2) AS avg_paid
FROM orders
WHERE status = 1;

-- Q11 卖得最多的 3 张票（销量按 quantity 累加，只算已支付）
SELECT t.id, t.title, SUM(o.quantity) AS sold
FROM orders o
         JOIN ticket t ON t.id = o.ticket_id
WHERE o.status = 1
GROUP BY t.id, t.title
ORDER BY sold DESC
LIMIT 3;

-- Q12 从来没被下过单的票（LEFT JOIN 后右表为 NULL）
-- 结果应该是 id = 6「校园音乐节·早鸟」
SELECT t.id, t.title
FROM ticket t
         LEFT JOIN orders o ON o.ticket_id = t.id
WHERE o.id IS NULL;

-- Q13 订单 id = 4 的详情（三表 JOIN）
SELECT o.id AS order_id,
       u.username,
       t.title,
       o.quantity,
       o.amount
FROM orders o
         JOIN `user` u ON u.id = o.user_id
         JOIN ticket t ON t.id = o.ticket_id
WHERE o.id = 4;

-- Q14 金额高于平均值的订单
-- 子查询先算出平均值，再拿每行去比
SELECT id, user_id, amount
FROM orders
WHERE amount > (SELECT AVG(amount) FROM orders)
ORDER BY amount DESC;

-- Q15 按天统计订单数（只统计 11 月）
SELECT DATE_FORMAT(created_at, '%Y-%m-%d') AS d,
       COUNT(*)                            AS cnt
FROM orders
WHERE created_at >= '2026-11-01 00:00:00'
  AND created_at < '2026-12-01 00:00:00'
GROUP BY d
ORDER BY d;

-- Q16 待支付且创建超过 15 分钟
-- 这就是项目里「延迟关单」要扫的那批单：状态 + 时间双条件
SELECT id, user_id, ticket_id, created_at
FROM orders
WHERE status = 0
  AND created_at < NOW() - INTERVAL 15 MINUTE;

-- Q17 扣库存 + 写流水，用事务保证一起成功
-- 注意 WHERE 里带上 stock >= 2，即使忘了加锁也不会扣成负数
START TRANSACTION;
UPDATE ticket
SET stock = stock - 2
WHERE id = 2
  AND stock >= 2;
-- 在 MySQL 里执行完这句可以看 ROW_COUNT()：1 表示扣到了，0 表示库存不够
INSERT INTO stock_log (ticket_id, change_qty, reason)
VALUES (2, -2, 'deduct');
COMMIT;
-- 任何一步失败就 ROLLBACK;

-- Q18 每张票的已支付销量 + 取消单数（条件聚合，一次扫表出两个指标）
SELECT t.id,
       t.title,
       SUM(CASE WHEN o.status = 1 THEN o.quantity ELSE 0 END) AS paid_qty,
       SUM(CASE WHEN o.status = 2 THEN 1 ELSE 0 END)          AS cancel_cnt
FROM ticket t
         LEFT JOIN orders o ON o.ticket_id = t.id
GROUP BY t.id, t.title
ORDER BY t.id;

-- Q19 给 (status, price) 建联合索引
-- 为什么是这个顺序：查询先按 status 过滤，再按 price 排序，
-- 索引前缀是 status 才能既过滤又免掉排序（避免 Using filesort）
CREATE INDEX idx_status_price ON ticket (status, price);

EXPLAIN SELECT id, title, price
        FROM ticket
        WHERE status = 1
        ORDER BY price DESC;

-- 表里只有 6 行，理论上优化器可能选全表扫描（type=ALL）。
-- 强制走索引再看一次，对比 key 和 Extra：
EXPLAIN SELECT id, title, price
        FROM ticket FORCE INDEX (idx_status_price)
        WHERE status = 1
        ORDER BY price DESC;

-- 实测结果（MySQL 8.4.0，本表 6 行，上面两条 EXPLAIN 都是这个结果）：
--   type = ref
--   key  = idx_status_price
--   Extra = Backward index scan     ← 没有 Using filesort
-- 说明索引既做了过滤（status = 1），又免掉了排序（price DESC 靠索引反向扫）。
-- 反过来如果建的是 (price, status)，前缀是 price，过滤条件就用不上索引，只能全表扫。
-- 数据量大了之后（十几万行）这个差距非常明显，这就是「最左前缀」的实战意义。

-- Q20 超卖复现 + 修复
-- 第 1 步：造一张库存只有 1 的票
INSERT INTO ticket (id, title, price, stock, status, start_time)
VALUES (99, '超卖演示', 1.00, 1, 1, NOW());

-- 第 2 步：开两个查询窗口，两边都执行 SELECT，都会看到 stock = 1
--   SELECT stock FROM ticket WHERE id = 99;

-- 第 3 步：两个窗口依次执行下面这句（中间不要刷新数据）
--   UPDATE ticket SET stock = stock - 1 WHERE id = 99;

-- 第 4 步：再查一次，stock = -1。程序以为卖出 1 张，实际卖了 2 张 —— 超卖。

-- 第 5 步：不会超卖的写法（把判断压进 WHERE，交给数据库原子完成）
UPDATE ticket SET stock = stock - 1 WHERE id = 99 AND stock > 0;
-- 判断是否成功：看这条 UPDATE 的影响行数（ROW_COUNT() / JDBC 的 updateCount）
--   1 = 扣减成功
--   0 = 已经卖完了，直接告诉用户「售罄」
-- 面试可以这么讲：
--   「数据库这条 UPDATE 是原子的，但每次都打到库上，秒杀扛不住；
--     所以真实方案是把判断挪到 Redis 里用 Lua 脚本原子预扣减，
--     数据库只负责最终一致性扣减。」

-- 常见坑：MySQL 8 默认开了 ONLY_FULL_GROUP_BY，
-- SELECT 里非聚合的列必须出现在 GROUP BY 中，否则直接报错。
