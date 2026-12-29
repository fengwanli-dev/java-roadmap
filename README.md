# java-roadmap

学 Java 后端的记录，2027 届。2026 年 11 月底开始的，练习、笔记、踩过的坑都往这里放。进度表在 [PROGRESS.md](PROGRESS.md)，完成一项勾一项，没完成的也留着，不删。

主项目不在这里，在 [seckill-ticket](https://github.com/fengwanli-dev/seckill-ticket)，已经部署上线了。这个仓库就是打基础的地方。

## 里面有什么

- `w0_basics/` — Java 基础练习。里面有个 ArrayList 扩容实验，反射读 `elementData` 看容量怎么涨：10 → 15 → 22 → 33 → 49 → 73，实测的。
- `w1_mysql/` — MySQL 练习，`practice.sql` 是题目，`answers.sql` 是答案，笔记在 `NOTES.md`。
- `w3_redis/` — Redis 笔记，还在补。
- `Hello.java` — 刚装好 JDK 时跑的第一个文件，留着没删。

目录名用下划线不用连字符，Java 包名不让有连字符，建包的时候踩过这个坑。

## 怎么跑

`w0_basics` 里的实验要 JDK 17。反射读 `java.util` 内部字段得先开模块，不然直接报错：

```bash
javac -encoding UTF-8 -d out/production/java-roadmap w0_basics/ArrayListGrowth.java
java --add-opens java.base/java.util=ALL-UNNAMED -cp out/production/java-roadmap w0_basics.ArrayListGrowth
```

## 提交习惯

commit message 用英文短句，`feat:` / `fix:` / `docs:` / `chore:` 开头。中文在 PowerShell 里提交会乱码，试过一次就改了。
