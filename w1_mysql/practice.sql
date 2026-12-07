-- w1_mysql · 20 道题
-- 规则：每题先自己想，写出来跑一遍，再去 answers.sql 对答案。
-- 卡住 30 分钟以上就看一眼答案的解释，然后合上重写一遍。

USE seckill_demo;

-- Q1  查所有在售的票（status = 1），只要 id、title、price，按价格从高到低。
SELECT id, title, price
FROM ticket
WHERE status = 1
ORDER BY price DESC;


-- Q2  查出库存已经是 0 的票。
SELECT id, title, stock
FROM ticket
WHERE stock = 0;


-- Q3  查出价格在 100 到 500 之间（含两端）的票，按价格升序。
SELECT id, title, price
FROM ticket
WHERE price BETWEEN 100 AND 500
ORDER BY price ASC;


-- Q4  查出票名里带「演唱会」的票。
SELECT id, title, price
FROM ticket
WHERE title LIKE '%演唱会%'
ORDER BY price DESC;

-- Q5  查出最便宜的 3 张票（只看 id、title、price）。
SELECT id, title, price
FROM ticket
ORDER BY price ASC
LIMIT 3;

-- Q6  一共有多少个用户？
SELECT COUNT(*) AS user_count
FROM `user`;

-- Q7  每种订单状态（0 / 1 / 2）各有多少单？结果两列：status、单数。
SELECT status, COUNT(*) AS order_count
FROM `orders`
GROUP BY status;


-- Q8  每个用户的订单总金额。**没下过单的用户也要出现在结果里，金额显示 0**。
--     提示：这个问题决定了你用 INNER JOIN 还是 LEFT JOIN。
SELECT u.id, u.username, IFNULL(SUM(o.amount), 0) AS total_amount
FROM `user` u
LEFT JOIN `orders` o ON o.user_id = u.id
GROUP BY u.id, u.username
ORDER BY total_amount DESC;


-- Q9  下单次数大于 1 的用户，显示 user_id 和单数。
SELECT user_id, COUNT(*) AS order_count
FROM `orders`
GROUP BY user_id
HAVING COUNT(*) > 1;


-- Q10 所有「已支付」订单的平均金额，保留 2 位小数。
SELECT ROUND(AVG(amount), 2) AS avg_amount
FROM `orders`
WHERE status = 1;


-- Q11 卖得最多的 3 张票（销量 = quantity 之和，只算已支付的），按销量倒序。
SELECT t.id, t.title, SUM(o.quantity) AS total_quantity
FROM `orders` o
JOIN ticket t ON t.id = o.ticket_id
WHERE o.status = 1
GROUP BY t.id, t.title
ORDER BY total_quantity DESC, t.id   -- 销量并列时拿 id 兜底，顺序才稳定
LIMIT 3;

-- Q12 从来没有被下过单的票。
SELECT t.id, t.title
FROM ticket t
LEFT JOIN `orders` o ON o.ticket_id = t.id
WHERE o.id IS NULL;


-- Q13 查订单 id = 4 的详情：订单号、用户名、票名、数量、金额。
SELECT o.id AS order_id, u.username, t.title, o.quantity, o.amount
FROM `orders` o
JOIN `user` u ON u.id = o.user_id
JOIN ticket t ON t.id = o.ticket_id
WHERE o.id = 4;


-- Q14 金额高于「全部订单平均金额」的订单，按金额从高到低。
SELECT o.id, u.username, t.title, o.quantity, o.amount
FROM `orders` o
JOIN `user` u ON u.id = o.user_id
JOIN ticket t ON t.id = o.ticket_id
WHERE o.amount > (SELECT AVG(amount) FROM `orders`)
ORDER BY o.amount DESC;


-- Q15 按天统计每天的订单数，只要 11 月的，按日期升序。
--     提示：DATE_FORMAT 或 DATE()
SELECT DATE_FORMAT(created_at, '%Y-%m-%d') AS d, COUNT(*) AS order_count
FROM `orders`
WHERE created_at >= '2026-11-01 00:00:00'
  AND created_at < '2026-12-01 00:00:00'
GROUP BY d
ORDER BY d;


-- Q16 找出「待支付、且创建已经超过 15 分钟」的订单。
--     这就是 1 月项目里「延迟关单」要关掉的那批单，SQL 会一模一样。
SELECT id, user_id, ticket_id, created_at
FROM `orders`
WHERE status = 0
  AND created_at < NOW() - INTERVAL 15 MINUTE;


-- Q17 把票 id = 2 的库存扣 2，同时往 stock_log 写一条 -2 的流水。
--     要求：两条语句要么都成功，要么都不生效（用事务，自己加上 BEGIN / COMMIT）。
--     ⚠️ 这段会真的改数据：每跑一次，票 2 的库存就少 2。
START TRANSACTION;

UPDATE ticket
SET stock = stock - 2
WHERE id = 2
  AND stock >= 2;                 -- 库存不足时影响 0 行，扣不成负数

-- 流水必须跟着「到底扣没扣到」走：UPDATE 影响 0 行就说明没扣到，
-- 这时候再写 -2 就会出现「库存没减、流水却记了扣减」，两边对不上。
-- ROW_COUNT() 要在 UPDATE 之后立刻读，中间夹一条 SELECT 它就变成 -1 了。
INSERT INTO stock_log (ticket_id, change_qty, reason)
SELECT 2, -2, 'deduct' FROM DUAL WHERE ROW_COUNT() = 1;

COMMIT;                           -- 应用层看 updateCount：0 就直接返回「售罄」


-- Q18 统计每张票的「已支付销量」和「取消单数」，一张票一行。
--     提示：SUM(CASE WHEN ... THEN ... ELSE ... END) 叫条件聚合。
SELECT t.id,
       t.title,
       SUM(CASE WHEN o.status = 1 THEN o.quantity ELSE 0 END) AS paid_qty,
       SUM(CASE WHEN o.status = 2 THEN 1 ELSE 0 END)          AS cancel_cnt
FROM ticket t
LEFT JOIN `orders` o ON o.ticket_id = t.id
GROUP BY t.id, t.title
ORDER BY t.id;


-- Q19 让 Q1 那条查询（WHERE status = 1 ORDER BY price DESC）能走索引：
--     1) 写出 CREATE INDEX 语句
--     2) 用 EXPLAIN 看 key 列有没有用上
--     注意：表只有 6 行，优化器可能仍然选全表扫描。用 FORCE INDEX(idx名字) 再 EXPLAIN 一次对比。

-- 1) status 过滤 + price 排序 → 建联合索引 (status, price)
--    答案就是这一条：
--    CREATE INDEX idx_status_price ON ticket (status, price);
--    MySQL 的 CREATE INDEX 没有 IF NOT EXISTS，重复执行会报 1061 Duplicate key name，
--    所以下面先查 information_schema，索引已经存在就跳过，保证整份文件可以反复跑。
SET @idx_exists := (SELECT COUNT(*) FROM information_schema.STATISTICS
                    WHERE TABLE_SCHEMA = DATABASE()
                      AND TABLE_NAME   = 'ticket'
                      AND INDEX_NAME   = 'idx_status_price');
SET @ddl := IF(@idx_exists = 0,
               'CREATE INDEX idx_status_price ON ticket (status, price)',
               'DO 0');
PREPARE stmt FROM @ddl;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 2) 普通 EXPLAIN（小表可能仍走全表扫）
EXPLAIN SELECT id, title, price
        FROM ticket
        WHERE status = 1
        ORDER BY price DESC;

-- 强制走索引再对比一次
EXPLAIN SELECT id, title, price
        FROM ticket FORCE INDEX (idx_status_price)
        WHERE status = 1
        ORDER BY price DESC;

-- 看 key 列：type=ref、key=idx_status_price、Extra=Backward index scan（没有 Using filesort）


-- Q20 复现超卖（1 月项目里的第一个坑，先亲手造出来）
--     第 1 步：造一张库存只有 1 的票
--       INSERT INTO ticket (id, title, price, stock, status, start_time)
--       VALUES (99, '超卖演示', 1.00, 1, 1, NOW());
--
--     第 2 步：开两个查询窗口（IDEA 里点两次「新建查询控制台」），都执行：
--       SELECT stock FROM ticket WHERE id = 99;      -- 两个窗口都看到 1
--
--     第 3 步：两个窗口依次执行（中间别刷新）：
--       UPDATE ticket SET stock = stock - 1 WHERE id = 99;
--
--     第 4 步：再 SELECT stock —— 变成 -1 了。这就是超卖。
--
--     第 5 步：写出不会超卖的版本（一条 UPDATE 搞定，靠 WHERE 条件兜底），
--             并说明：怎么判断这次到底有没有扣成功？
--             （提示：看 UPDATE 影响行数）
--
--     不会超卖的写法：把「还有库存」的判断压进 WHERE，交给数据库原子执行
--     （这条是真会执行的 UPDATE；没造 id = 99 那行的话它是空操作，影响 0 行）
UPDATE ticket SET stock = stock - 1 WHERE id = 99 AND stock > 0;
--
--     怎么判断有没有扣成功：看这条 UPDATE 的影响行数
--       ROW_COUNT() = 1 → 扣减成功
--       ROW_COUNT() = 0 → 库存已经没了，直接返回「售罄」
