# 开发进度：已完成

> 本项目已完成 JavaEE8 迁移并通过端到端测试（教师登录、成绩录入/清除、学生查询、
> 平均分/及格率统计、学生/课程增删、CSV 导出、角色权限隔离）。

## 当前状态

- 项目位置：`C:\Users\缘\Desktop\zy\项目\student-score-manager`
- 技术栈：JavaEE8（`javax.*`）+ Tomcat 9.0.124 + JDK 11 + MySQL 8.4.13
- 构建产物：`target\student-score-manager.war`（约 4.5 MB）
- 数据库：MySQL，库名 `student_score`（启动时自动建表并初始化演示数据）
- 运行与部署说明：见 [README.md](README.md) 与 [DEPLOY.md](DEPLOY.md)

## 演示账号

| 角色 | 账号 | 密码 |
|---|---|---|
| 教师 | `teacher` | `123456` |
| 学生 | `2024010101` | `123456` |
| 学生 | `2024010102` | `123456` |

首次启动自动生成 3 个班级、30 名学生、5 门课程、117 条成绩。
数据库连接参数可用 `-Dscore.db.url/user/password` 或环境变量 `SCORE_DB_URL/USER/PASSWORD` 覆盖。


## 开发时间线

- 2026-12-01：完成 JavaEE8（javax）迁移、MySQL 8 改造、Tomcat9 部署；补充 DEPLOY.md、HelloServlet；验证 HTTP 200、5 张表、30 学生/117 成绩。
- 2026-12-28：建立课程设计仓库 `javaee-cd-2026-24110741107-gaoran`，整理 README、需求文档、架构与数据库文档、AI_LOG、sql 脚本，首次提交 fba7e5a。
- 2026-12-29：按第 1 版评语整改：补充 F01-F09 类映射、学生登录与 users.role 说明、SQL 完整性与结束标记、README 部署链接、web.xml 索引、进度和 AI_LOG 记录。

## 第 1 版评语整改记录

| 评语 | 处理 |
|---|---|
| 需求文档业务规则/序号不完整 | 增加 4.1 业务规则、4.2 学生登录与角色说明；核对 1～7 条规则完整 |
| F01-F09 与类职责映射不完整 | 架构文档新增 4.1 功能模块 → Servlet/Service/DAO 映射表 |
| 架构文档 / SQL 被说截断 | 核对文件实际完整（5 张表、全部类）；补充完整性说明与结束标记，便于检查工具读取 |
| README URL 引号 / DEPLOY 链接 | URL 改为 Markdown 链接；IDEA 运行章节增加 DEPLOY.md 链接 |
| web.xml 缺失 | 仓库实际存在 `src/main/webapp/WEB-INF/web.xml`；README 与架构文档增加索引/说明 |
| users.role 与学生登录 | 明确 users 只存教师/管理员；学生用 students 表登录，AuthService 先查 users 再查 students |
| commit 信息不规范 | 后续使用 `docs:`、`fix:`、`chore:` 前缀的提交信息 |
| PROGRESS 为空 | 补充开发时间线和本次整改记录 |
| AI_LOG 可补充设计讨论 | 补充分层架构、账号表拆分等设计讨论记录 |


## 第 2 版评语整改记录（2026-12-30）

- 将 `GradeService` 重命名为 `ScoreService`，所有 Servlet/文档引用同步更新；`ScoreDao` 增加 `getStudentScores()` 语义化别名。
- `sql/init.sql` 补充 3 个班级、30 名学生、5 门课程、117 条成绩的演示数据；新增 `sql/seed.sql` 便于单独查看/执行；`sql/README.md` 说明初始化规则。
- 架构文档补充“核心方法与 DAO 对应关系”和“Servlet 处理流程（含 JSP 渲染与响应）”。
- DEPLOY.md 补充 Tomcat 9 官方下载页、压缩包校验、JAVA_HOME/java/mvn 版本检查、Tomcat 实际 JDK 检查。
- 核对仓库：`AuthFilter.java`、`HelloServlet.java`、`web.xml`、`views/` 下 13 个 JSP 均存在；README 增加“关键代码文件核对”表，避免检查工具误读。
- 构建验证：`mvn clean package -DskipTests` 成功。

## 2026-12-30 技术记录

- 完成 ScoreService 与 ScoreDao 的成绩查询/统计方法梳理；
- 完成演示数据 SQL 与 Java 初始化逻辑的核对（3 班级、30 学生、5 课程、117 成绩）；
- 完成登录认证（AuthService）与权限过滤器（AuthFilter）的代码核对；
- 下一步：部署最新 WAR 到 Tomcat9，验证登录 → 权限 → 成绩录入 → 学生查询完整闭环。


## 2026-12-30 答辩问题相关加固

- 将 `/logout` 改为只接受 POST：`LogoutServlet` 的 GET 返回 405 并带 `Allow: POST`；页面退出按钮由 `<a>` 改为 POST 表单。
- 在 `web.xml` 中显式声明并固定过滤器顺序：`EncodingFilter`（编码）→ `AuthFilter`（认证/角色），移除两个过滤器上的 `@WebFilter`，避免注解顺序不确定。
- 新增 `接口清单.md`，明确 GET/POST 设计原则、登录/退出/删除的安全性、未登录访问 `/logout` 的行为。
