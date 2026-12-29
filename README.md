# java-roadmap

学 Java 的记录，2026 年 11 月底开始。进度在 [PROGRESS.md](PROGRESS.md)，没做完的也在里面留着。

- `w0_basics/` 基础练习，有个 ArrayList 扩容实验，实测容量是 10 → 15 → 22 → 33 → 49 → 73
- `w1_mysql/` SQL 练习和笔记
- `w3_redis/` Redis 笔记，还没补完
- `Hello.java` 第一个文件，没删

主项目在 [seckill-ticket](https://github.com/fengwanli-dev/seckill-ticket)。

跑 `w0_basics` 的实验要 JDK 17，反射读 `java.util` 内部字段得加 `--add-opens java.base/java.util=ALL-UNNAMED`，不加直接报错，我踩过。

commit message 用英文，中文在 PowerShell 里提交会乱码。
