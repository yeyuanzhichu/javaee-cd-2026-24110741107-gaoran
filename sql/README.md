# 数据库脚本说明

本目录是课程设计要求的数据库脚本，包含：

| 文件 | 说明 |
|---|---|
| `init.sql` | 创建 `student_score` 数据库、执行全部建表语句，并包含 3 个班级/30 名学生/5 门课程/117 条成绩的演示数据 |
| `schema.sql` | 只包含建表语句，与 `src/main/resources/db/schema.sql` 一致，应用启动时自动执行 |
| `seed.sql` | 演示数据插入脚本（3 个班级、30 名学生、5 门课程、117 条成绩，教师/学生默认密码 `123456`） |

## 5 张表

1. `users`：教师/管理员账号（`role` 只允许 `TEACHER`、`ADMIN`）
2. `classes`：班级
3. `students`：学生档案（含登录密码哈希，学生用学号登录）
4. `courses`：课程
5. `scores`：成绩（学生-课程唯一，分数 0～100）

## 学生登录说明

学生不在 `users` 表中，而是保存在 `students` 表，使用 `student_no` + `password_hash` 登录。
`AuthService` 先查 `users`（教师），查不到再查 `students`（学生）；登录成功后学生角色为 `STUDENT`。
因此 `users.role` 的 CHECK 约束不需要包含 `STUDENT`。

## 执行方式

```bash
mysql -h127.0.0.1 -uroot -p < sql/init.sql
```

应用启动时也会由 `DatabaseInitializer` 自动执行 `schema.sql`，并在空库时写入 3 个班级、30 名学生、5 门课程、117 条成绩。
`init.sql` 中的演示数据与 `DatabaseInitializer` 的初始化规则一致；如果先执行了 `init.sql`，应用启动时会检测到 `students` 表非空而跳过重复初始化。
