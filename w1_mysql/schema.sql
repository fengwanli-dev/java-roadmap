-- w1_mysql · 票务秒杀系统的练习库
-- 用法：在 MySQL 里整份执行（IDEA 数据库工具里右键 -> Run，或命令行 source）
-- 注意：会 DROP 掉旧的 seckill_demo 库，别在正式库上跑

DROP DATABASE IF EXISTS seckill_demo;
CREATE DATABASE seckill_demo DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE seckill_demo;

-- ---------------------------------------------------------------- 用户
CREATE TABLE `user` (
  id         BIGINT      NOT NULL AUTO_INCREMENT COMMENT '用户 id',
  username   VARCHAR(32) NOT NULL COMMENT '用户名',
  phone      VARCHAR(20) NOT NULL COMMENT '手机号',
  created_at DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_phone (phone)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT '用户表';

-- ---------------------------------------------------------------- 票（商品）
CREATE TABLE `ticket` (
  id         BIGINT        NOT NULL AUTO_INCREMENT COMMENT '票 id',
  title      VARCHAR(64)   NOT NULL COMMENT '票名',
  price      DECIMAL(10, 2) NOT NULL COMMENT '单价',
  stock      INT           NOT NULL DEFAULT 0 COMMENT '库存',
  status     TINYINT       NOT NULL DEFAULT 1 COMMENT '1 在售 / 0 下架',
  start_time DATETIME      NOT NULL COMMENT '开抢时间',
  PRIMARY KEY (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT '票表';

-- ---------------------------------------------------------------- 订单
CREATE TABLE `orders` (
  id         BIGINT         NOT NULL AUTO_INCREMENT,
  user_id    BIGINT         NOT NULL,
  ticket_id  BIGINT         NOT NULL,
  quantity   INT            NOT NULL DEFAULT 1,
  amount     DECIMAL(10, 2) NOT NULL,
  status     TINYINT        NOT NULL DEFAULT 0 COMMENT '0 待支付 / 1 已支付 / 2 已取消',
  created_at DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  paid_at    DATETIME       NULL,
  PRIMARY KEY (id),
  KEY idx_user (user_id),
  KEY idx_ticket_status (ticket_id, status),
  CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES `user` (id),
  CONSTRAINT fk_orders_ticket FOREIGN KEY (ticket_id) REFERENCES `ticket` (id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT '订单表';

-- ---------------------------------------------------------------- 库存流水
CREATE TABLE `stock_log` (
  id         BIGINT      NOT NULL AUTO_INCREMENT,
  ticket_id  BIGINT      NOT NULL,
  change_qty INT         NOT NULL COMMENT '负数扣减 / 正数回补',
  reason     VARCHAR(32) NOT NULL COMMENT 'deduct / rollback / init',
  created_at DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_ticket (ticket_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT '库存流水';

-- ---------------------------------------------------------------- 种子数据
INSERT INTO `user` (id, username, phone, created_at) VALUES
(1, 'fengwanli', '18300000001', '2026-11-01 10:00:00'),
(2, 'zhangsan',  '18300000002', '2026-11-05 11:30:00'),
(3, 'lisi',      '18300000003', '2026-11-12 09:15:00'),
(4, 'wangwu',    '18300000004', '2026-11-20 20:00:00'),
(5, 'zhaoliu',   '18300000005', '2026-11-25 08:45:00');

INSERT INTO `ticket` (id, title, price, stock, status, start_time) VALUES
(1, '校园歌手大赛·VIP',      288.00, 100, 1, '2026-12-01 20:00:00'),
(2, '校园歌手大赛·普通',      88.00, 500, 1, '2026-12-01 20:00:00'),
(3, '跨年演唱会·内场',       688.00,  50, 1, '2026-12-31 20:00:00'),
(4, '跨年演唱会·看台',       188.00, 300, 1, '2026-12-31 20:00:00'),
(5, '元旦相声专场',           120.00,   0, 0, '2027-01-01 19:30:00'),
(6, '校园音乐节·早鸟',         66.00, 200, 1, '2026-12-20 12:00:00');

INSERT INTO `orders` (id, user_id, ticket_id, quantity, amount, status, created_at, paid_at) VALUES
(1, 1, 1, 1, 288.00, 1, '2026-11-20 20:01:00', '2026-11-20 20:02:00'),
(2, 2, 1, 2, 576.00, 1, '2026-11-20 20:01:30', '2026-11-20 20:03:00'),
(3, 3, 2, 1,  88.00, 0, '2026-11-21 09:00:00', NULL),
(4, 1, 2, 3, 264.00, 1, '2026-11-22 10:00:00', '2026-11-22 10:05:00'),
(5, 4, 3, 1, 688.00, 2, '2026-11-23 21:00:00', NULL),
(6, 5, 4, 2, 376.00, 1, '2026-11-24 12:30:00', '2026-11-24 12:31:00'),
(7, 2, 4, 1, 188.00, 0, '2026-11-25 19:00:00', NULL),
(8, 1, 4, 1, 188.00, 1, '2026-11-26 08:10:00', '2026-11-26 08:11:00'),
(9, 3, 1, 1, 288.00, 0, '2026-11-27 22:00:00', NULL),
(10, 5, 2, 2, 176.00, 1, '2026-11-28 07:20:00', '2026-11-28 07:21:00'),
(11, 4, 2, 1,  88.00, 2, '2026-11-28 10:00:00', NULL),
(12, 2, 5, 1, 120.00, 1, '2026-11-28 11:00:00', '2026-11-28 11:02:00');

INSERT INTO `stock_log` (ticket_id, change_qty, reason, created_at) VALUES
(1, 100, 'init',    '2026-11-01 10:00:00'),
(2, 500, 'init',    '2026-11-01 10:00:00'),
(1, -1,  'deduct',  '2026-11-20 20:01:00'),
(1, -2,  'deduct',  '2026-11-20 20:01:30'),
(3, -1,  'deduct',  '2026-11-23 21:00:00'),
(3, 1,   'rollback','2026-11-23 21:15:00');
