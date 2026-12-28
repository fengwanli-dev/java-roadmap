# 进度打卡 · 2027 春招 Java 后端

> 规则：**只有 push 到 GitHub 的 commit 才算完成。** 本地改完不算。
> 每完成一项就把 `[ ]` 改成 `[x]`。焦虑的时候别看抖音，看这张表。
> 完整日程见桌面「2027春招-Java后端作战计划.xlsx」，这里只记 GitHub 上看得见的产出。

## W0 · 环境与工具（11/28 – 11/29）

| 日期 | 任务 | 完成 |
| --- | --- | --- |
| 11/28 | 装 JDK 17（Temurin）+ 配 JAVA_HOME / PATH，`java -version` 通过 | [x] |
| 11/28 | 建 GitHub 仓库 `java-roadmap`，push 第一个 commit | [x] |
| 11/28 | 力扣 1. 两数之和，push | [x] |
| 11/28 | ArrayList 扩容实验 `ArrayListGrowth.java`，跑通并记下扩容序列 | [x] |
| 11/29 | 力扣 26. 删除有序数组中的重复项 | [ ] |
| 11/29 | 力扣 27. 移除元素 | [ ] |
| 11/29 | 力扣 9. 回文数 | [ ] |
| 11/29 | 集合二笔记：LinkedList / HashMap（扰动、2 的幂、0.75、树化 8）/ 泛型 / 异常 | [ ] |
| 11/29 | `StreamDemo.java`：用 Stream 重写集合操作，写 5 个练习 | [ ] |

扩容实测（JDK 17，`new ArrayList<>()` 一路 `add` 到 50）：

| 加到第几个元素 | 容量变成 |
| --- | --- |
| 1 | 10 |
| 11 | 15 |
| 16 | 22 |
| 23 | 33 |
| 34 | 49 |
| 50 | 73 |

规则：装不下就把容量变成 `old + (old >> 1)`，也就是 1.5 倍向下取整。扩容 = 新建数组 + 复制，O(n)。
所以**能预估大小时用 `new ArrayList<>(size)` 或 `ensureCapacity`**，别让它自己长。

## W1 · MySQL + JDBC（11/30 – 12/06）

| 日期 | 任务 | 完成 |
| --- | --- | --- |
| 11/30 | 上午：自测 10 题，补不熟的那块 | [ ] |
| 11/30 | 下午：装 MySQL 8（图形安装包，端口 3306），`w1_mysql/schema.sql` 跑通 | [x] |
| 12/01 | `practice.sql` 前 10 题（建库建表、数据类型、主键） | [x] |
| 12/02 | 索引原理 + 给表加索引，EXPLAIN 对比加索引前后（Q19） | [x] |
| 12/02 | `practice.sql` 后 10 题（多表 / 子查询 / 条件聚合） | [x] |
| 12/03 | 事务与隔离级别：两个会话手演「不可重复读」和「幻读」 | [ ] |
| 12/03 | `practice.sql` Q1–Q7 完成并 push（83e4bfe） | [x] |
| 12/03 | Q17 事务扣库存 + 写流水跑通 | [x] |
| 12/04 | 造 10 万条数据，把深分页 `limit 100000,10` 优化到毫秒级 | [ ] |
| 12/07 | `practice.sql` Q8–Q20 全部完成，脚本可重复跑（4e03d6d / 23f8b83） | [x] |
| 12/04 | 8 条统计 SQL（日销 / Top10 / 环比）存成文件 | [ ] |
| 12/05 | 手写 JDBC CRUD：增删改查 + 分页 + 条件查询 | [ ] |
| 12/06 | HikariCP 连接池 + 把 CRUD 改成带分页和条件查询，提交 | [ ] |
| 12/06 | Q20 亲手复现超卖（库存扣成 -1），并写一条不会超卖的 UPDATE | [ ] |

## W2 · Spring Boot 工程化（12/07 – 12/13，压缩为 5 天）

> 12/04–12/06 的索引失效 / 事务手演 / JDBC 手写未按计划执行，W2 只剩 5 天到 12/13 验收。
> 取舍：JWT、Redis、独立 JDBC 课全部往后放，验收只看「10 个接口 + 一键验收全通 + 能讲清」。

| 日期 | 任务 | 完成 |
| --- | --- | --- |
| 12/08 | 建独立工程 `seckill-ticket`（Spring Boot 3.5.16 + JDK17 + MyBatis-Plus 3.5.19） | [x] |
| 12/08 | `/hello` 与 `/db/ping` 跑通，确认连上 `seckill_demo`（6 票 / 12 单） | [x] |
| 12/09 | 分层骨架 + 8 个接口一次做完（票务 4 + 订单 4），curl 逐个验证 | [x] |
| 12/09 | Postman 集合 + `docs/api-stage1.md` 接口清单与错误码 | [x] |
| 12/09 | 原子扣库存跑通：下单扣减、取消回补、重复取消被拦 | [x] |
| 12/09 | 分层 Controller / Service / Mapper + Entity + 统一返回体 + 全局异常 | [x] |
| 12/09 | `GET /api/tickets` 查出 6 张票 | [x] |
| 12/09 | 分页查询 / 按 id 查 / 新增票 / 上下架，4 个接口 + Postman | [x] |
| 12/11 | 下单接口（库存校验 + `@Transactional`）+ `@Valid` | [x] |
| 12/10 | 超卖实验提前做完：200 并发下错误版本卖出 200 张、库存剩 78；正确版本 100 单成功、库存归零 | [x] |
| 12/10 | 可复现脚本 `loadtest.py` + 实验文档 `oversell.md` 一起进仓库 | [x] |
| 12/17 | 一键验收脚本 `docs/http/stage1.http` 跑通 10 个接口（11 个请求，11/11 符合预期） | [x] |
| 12/17 | 阶段一验收完成，记录见 `seckill-ticket/docs/acceptance/stage1-2026-12-17.md` | [x] |

工程位置：`C:\Users\fwlzs\IdeaProjects\seckill-ticket`（独立仓库，不放进本仓库）。

## W3 · Redis 预扣减（12/18 – 12/26，实际 12/24 一次补完）

> 12/18–12/23 学校实训在宁波，空档。12/24 一次补完 12/21–12/26 的工程内容；
> 理论部分（5 种类型 / 过期淘汰 / RDB-AOF / 三大缓存问题）**还没看**，要单独补。

| 日期 | 任务 | 完成 |
| --- | --- | --- |
| 12/24 | 装 Redis 5.0.14.1（`C:\Users\fwlzs\tools\redis`，开机自启脚本已放启动目录） | [x] |
| 12/24 | Spring Data Redis 接入（`StringRedisTemplate`，没单独抽 CacheService） | [x] |
| 12/24 | 启动预热 `preloadAll` + `GET /api/stats/redis-stock/{id}` 验证 | [x] |
| 12/24 | Lua 原子扣减 `stock_deduct.lua`（1 成功 / 0 不足 / -1 未预热） | [x] |
| 12/24 | 下单链路：Redis 预扣 → DB 原子兜底 → 失败回补；取消双回补 | [x] |
| 12/24 | 降级：`app.redis-stock.enabled` 开关 + 断掉 Redis 实测仍可下单 | [x] |
| 12/24 | 三组压测对比：A 先查后改 200 单 / B 纯 DB 100 单 / C Redis+DB 100 单 | [x] |
| 待补 | Redis 基础理论（5 类型、过期、淘汰、RDB/AOF、穿透/击穿/雪崩）→ 笔记已写 `w3_redis/NOTES.md`，12/27 自测 | [ ] |

细节：`seckill-ticket/docs/redis-pre-deduct.md`、`docs/experiments/redis-vs-db.md`。

## W5 · 关单 / 幂等 / 限流（12/28 起，实训期晚上做）

| 日期 | 任务 | 完成 |
| --- | --- | --- |
| 12/28 | 超时关单：@Scheduled 扫表（30s）+ 条件更新 `status=0→3` 幂等 + 回补 DB/Redis（实测 1 分钟阈值通过） | [x] |
| 12/29 | 幂等：orders 唯一索引 + 重复提交压测 | [ ] |
| 12/30 | 限流：Guava RateLimiter + 429 | [ ] |
| 12/31 | 异常兜底：逐接口扫异常分支 + 日志 | [ ] |

细节：`seckill-ticket/docs/order-timeout.md`。

## 已踩过的坑（写下来就不会再踩第二次）

1. `java -version` 提示找不到命令：PATH 改对了，但终端进程是旧的。**关掉终端重开**，IDEA 也要退出重进。
2. git 提交中文报错 / 乱码：PowerShell 5.1 会把中文参数搞坏。**commit message 一律用英文**，格式 `feat: xxx`。
3. IDEA 建包报「无效的软件包名称」：包名里**不能有空格和全角字符**，`w0_basics` 这种下划线命名是对的（Java 包名不能有连字符）。
4. 反射读 `ArrayList.elementData` 报错：JDK 17 模块化，要加 `--add-opens java.base/java.util=ALL-UNNAMED`。
5. IDEA 里跑程序报 `ClassNotFoundException`：文件里有 `package w0_basics;`，主类就得写全名 `w0_basics.ArrayListGrowth`，包名必须和目录对应。
6. 对**已经 push 过的 commit 做 amend**，会生成新 hash 让本地和远端分叉，推送被拒。已推送的想改就再提一条新的。
7. 文件在 IDEA 里开着时，从外部改盘上的内容会被 IDE 的缓存覆盖。**改之前先关掉那个标签页。**
8. `practice.sql` 不能整份无脑重跑：`CREATE INDEX` 第二次报 `1061 Duplicate key name`，Q17 每跑一次库存就少 2。**建索引前先查 `information_schema`（MySQL 没有 `CREATE INDEX IF NOT EXISTS`）；流水要用 `ROW_COUNT() = 1` 兜住，而且别在 UPDATE 和它之间夹 SELECT —— 夹了 `ROW_COUNT()` 就变成 -1。**

9. IDEA 新建 Spring Boot 项目时模板默认给 **Spring Boot 4.x**，而 MyBatis-Plus 只支持 3.x。**建完第一件事是把 pom 里的 parent 版本改回 3.5.x**，否则接数据库必挂。
10. Maven Central 在国内经常直接超时（卡住 10 分钟不动）。**在 `~/.m2/settings.xml` 配阿里云镜像**：`https://maven.aliyun.com/repository/public`。

11. **不用装 Postman 也能批量验接口**：IDEA Ultimate 自带 HTTP Client，写一个 `.http` 文件（`###` 分隔请求），点 `Run All Requests in File` 一次跑完；响应原文存在 `.idea/httpRequests/`（已 gitignore），排查时直接翻文件比看界面快。

12. `git push` 报 `Failed to connect to github.com port 443`：先 `Resolve-DnsName github.com`。如果解析出 `57.155.x.x` / `20.247.x.x` 这类非 GitHub 真实 IP，就是 **DNS 被污染**，不是账号或网络问题。真实 IP（`20.205.243.166` / `140.82.114.4` / `20.27.177.113`）在 `hosts` 里固定一行即可。判断依据：`api.github.com` 能通而 `github.com` 不通，一定是这一条。

13. **PowerShell 5.1 的 `.ps1` 文件如果是 UTF-8 无 BOM，中文会被按 GBK 读成乱码**（`压测票` → `鍘嬫祴绁`），而且命令行传给 `mysql.exe` 的中文参数也会乱。要么脚本存成 **UTF-8 with BOM**，要么脚本里别写中文字面量（走环境变量或只处理 ASCII）。12/24 压测票标题就是这样变成乱码的。

## 下一步（不做别的）

> 学校实训到 **1/15** 结束：工作日只排晚上 1.5h，周末 4h。白天挤不出时间就别硬挤，按这张表走。

- 12/27（日）：读 `w3_redis/NOTES.md` 1–4 节，做 7 道自测题（理论这块必须自己过一遍）
- 12/28–12/31 晚：延迟关单（@Scheduled）→ 幂等（唯一索引）→ 限流（RateLimiter）→ 异常兜底
- 01/02–01/03 周末：整体压测 v2 + 架构图 + README 草稿
- 01/04–01/09：服务器 + Docker Compose + 公网部署 + Nginx + 公网验收（**01/04 前必须有服务器**）
- 01/10–01/15：讲稿 → 录屏 → 简历 → README 定稿 → 总验收
- 01/16–01/18：缓冲 + 交付
- 短链接项目已砍（12/17 重排决定）；MQ 暂不在主线
- 完整排期见 `E:\desktop\jh\2027春招-Java后端作战计划-1202修订版.xlsx` 日计划页

## 硬线

| 节点 | 日期 |
| --- | --- |
| 阶段一验收（10 个接口 + 一键验收全通） | 2026-12-13（实际 12-17 完成） |
| 项目 demo 通过 | 2027-01-18 |
| 开始投递 | 2027-01-25 |
| 兜底决策（0 offer 就转测试开发） | 2027-03-31 |
| 最晚接受 offer | 2027-05-31 |
