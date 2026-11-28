# java-roadmap

2027 届 · Java 后端学习与实战记录

## 目标

- 2026.12 – 2027.01 打通 Java → MySQL → Spring Boot → Redis → 消息队列
- 2027.01.18 前产出一个可公网访问的票务秒杀系统

## 仓库结构

| 目录 / 文件 | 内容 |
| --- | --- |
| `Hello.java` | 环境验证 |
| `w0_basics/` | Java 基础：集合、异常、IO、Lambda |
| `w1_mysql/` | MySQL 与 JDBC 练习 |
| `w2_springboot/` | Spring Boot 3 分层与接口 |
| `PROGRESS.md` | 每日打卡与踩坑记录 |

> 目录随学习进度逐步补齐。Java 包名不能含连字符，所以目录统一用下划线。

## 进度

- [x] 2026-11-28 环境搭建：JDK 17、Git、GitHub 仓库初始化
- [x] 2026-11-28 ArrayList 扩容实验：反射读 elementData，实测 10 → 15 → 22 → 33 → 49 → 73
- [ ] Java 基础（集合 / 异常 / IO / Lambda）
- [ ] MySQL 与 JDBC
- [ ] Spring Boot 3 三层结构 + REST 接口
- [ ] Redis 缓存与分布式锁
- [ ] 票务秒杀系统上线

## 怎么跑

`w0_basics` 里的实验需要 JDK 17；反射读取 `java.util` 内部字段要先开模块：

```bash
javac -encoding UTF-8 -d out/production/java-roadmap w0_basics/ArrayListGrowth.java
java --add-opens java.base/java.util=ALL-UNNAMED -cp out/production/java-roadmap w0_basics.ArrayListGrowth
```

## 记录方式

每个学习日至少一次 commit，commit message 统一用英文短句：

```
feat:  新增功能
fix:   修复问题
docs:  文档
chore: 杂项（构建、配置）
```