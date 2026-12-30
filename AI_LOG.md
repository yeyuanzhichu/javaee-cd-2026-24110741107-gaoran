# AI_LOG

> 本文件记录本次课程设计中 AI 工具的实际使用情况，包括使用的提示词、AI 输出、人工修改和验证结果。
> 记录日期：2026-12-01（JavaEE8 迁移与部署）、2026-12-28（课程设计仓库整理与文档补充）。

## 1. 使用的 AI 工具

- **工具**：DeepSeek 编程助手（在 DeepSeek Harness / IDE 环境中使用）
- **使用范围**：代码迁移、SQL 兼容性、部署文档、仓库文档整理、错误排查
- **基本流程**：AI 生成 → 人工逐行审查 → 本地编译 → 虚拟机部署 → HTTP/数据库验证 → 记录问题

## 2. 对话与使用记录

| 日期 | 任务 | 提示词/输入（摘要） | AI 输出（摘要） | 人工审查与修改 | 验证结果 |
|---|---|---|---|---|---|
| 2026-12-01 | 技术栈迁移 | “把现有 Jakarta EE 10 + H2 项目迁移到 JavaEE8（`javax.*`）+ Tomcat9 + JDK11 + MySQL8” | 给出 `javax.servlet-api` 4.0.1、`jstl` 1.2、MySQL 驱动依赖；把 Java 中 `jakarta.servlet` 替换为 `javax.servlet`；JSP taglib 改为 `http://java.sun.com/jsp/jstl/...`；H2 改 MySQL；`schema.sql` 改 `AUTO_INCREMENT`/`utf8mb4` | 逐文件核对 import；保留 `provided` 范围；修正 MySQL 不支持的 `NULLS LAST`；处理 MySQL `auth_socket` 认证 | `mvn clean package` 成功；WAR 部署到 Tomcat9；访问返回 200；MySQL 建表 5 张、30 学生、117 条成绩 |
| 2026-12-01 | 依赖范围检查 | “检查 `javax.servlet-api`、`jsp-api` 是否应 provided” | 建议 Tomcat 提供 API，依赖设 `provided` | 确认 Tomcat9 提供 Servlet/JSP API，避免 WAR 重复打包 | WAR 可在 Tomcat9 正常部署 |
| 2026-12-01 | MySQL 排序兼容 | “MySQL 不支持 `NULLS LAST`，怎么改？” | 建议 `ORDER BY average_score IS NULL, average_score DESC` | 检查 `StudentDao` 的 SQL，按 MySQL 语义修改 | 列表页正常，空成绩排在最后 |
| 2026-12-01 | MySQL 认证 | “MySQL root 报 1698 `auth_socket`” | 建议 `ALTER USER ... IDENTIFIED WITH caching_sha2_password` | 在虚拟机实际执行并验证登录 | `mysql -h127.0.0.1 -uroot -p...` 成功 |
| 2026-12-01 | 健康检查 | “加一个 `/hello` Servlet，方便验证部署” | 生成 `HelloServlet`：`@WebServlet("/hello")`、UTF-8、`name` 参数、生命周期日志 | 加入 `init/doGet/destroy` 日志；把 `/hello` 加入 `AuthFilter` 放行路径 | `/hello` 返回 200；日志出现 `HelloServlet init/service` |
| 2026-12-01 | 部署文档 | “给项目写一份 DEPLOY.md，别人能照着重跑” | 生成含 JDK11、Maven、Tomcat9、MySQL8、建库、构建、部署、常见故障的部署说明 | 核对虚拟机实际路径 `/opt/tomcat9`、端口 8080、数据库名 `student_score`，按实际修订 | 按文档可在 Ubuntu 虚拟机复现；curl 返回 200 |
| 2026-12-01 | 旧文案清理 | “检查代码里还有没有 Jakarta/H2/Tomcat10 这种旧文案” | 找出 `login.jsp` 页脚、`README`、`代码导读`、`PROGRESS`、`run.bat/stop.bat` 中的旧栈描述 | 修改页脚为 JavaEE8/Servlet/MySQL8；README 改为 javax/Tomcat9/MySQL8；脚本改 Tomcat9；保留“不能使用 Tomcat10”的警告 | 页面无 Jakarta/H2；重新部署后 200 |
| 2026-12-28 | 需求文档 | “按课程设计要求生成需求文档” | 生成角色、功能需求表、业务规则、非功能需求、技术基线、验收标准 | 核对项目实际功能与数据库约束，删除不存在的功能描述 | 与代码/数据库一致 |
| 2026-12-28 | 架构与数据库文档 | “生成架构与数据库文档，包含 ER 图” | 生成分层架构、请求流程、类职责、5 张表 ER 图、索引/外键、初始化与部署说明 | 对照 `schema.sql` 和代码包结构逐项核对 | 表结构、外键、页面功能一致 |
| 2026-12-28 | 仓库整理 | “课程设计要按 javaee-cd-年份-学号-姓名拼音 建仓库，仓库要有 README、数据库脚本、AI_LOG、需求文档、架构与数据库文档” | 建议仓库结构、文档命名和提交方式 | 建立新仓库；复制代码；补充文档和 `sql/` 脚本；只提交项目需要的文件 | 新仓库文件齐全，可作为课程设计提交仓库 |

## 3. AI 建议与课程基线的冲突

| AI 建议 | 冲突点 | 处理 | 验证 |
|---|---|---|---|
| 继续使用 Jakarta EE 10 / Tomcat 10 | 课程明确要求 JavaEE8（`javax.*`）+ Tomcat9，禁止 `jakarta.*` 与 Tomcat10+ | 拒绝该建议，整体迁移到 `javax.servlet` + Tomcat9 | Tomcat9 部署成功，无 `ClassNotFoundException` |
| 使用 `ORDER BY ... NULLS LAST` | MySQL 不支持该语法 | 改为 MySQL 兼容写法 | 查询正常，空值排最后 |
| 页面文案继续使用 Jakarta/H2 | 与实际技术栈不一致，也会误导检查 | 清理旧文案，改为 JavaEE8/Servlet/MySQL8 | 页面、README、脚本一致 |

## 4. 未使用 AI 直接生成/伪造的内容

- 部署验证截图、课程设计报告截图、搭档部署截图均来自真实运行环境；AI 只用于整理文字和代码，不伪造 IP、时间、日志或他人部署结果。
- 搭档项目的兼容性问题（Jakarta EE 10 + Tomcat10）来自实际克隆与部署记录；仅记录事实和部分成功的结论，不修改搭档代码冒充成功。
- 数据统计结果（30 学生、117 条成绩、5 张表、HTTP 200）来自实际命令输出，不凭 AI 推测填写。

## 5. 结论

AI 在批量迁移、依赖/配置调整、模板化文档和常见错误排查上效率较高；在版本兼容、部署环境、数据库方言等问题上需要人工核对。最有效的流程是“AI 给方案 → 人工改代码 → 编译 → 部署 → 访问/数据库验证 → 记录”，未经验证的 AI 输出不直接作为最终结果。


## 6. 设计阶段 AI 辅助讨论（补充）

| 主题 | 讨论要点 | 采用结论 |
|---|---|---|
| 分层架构 | 讨论 JSP 与 JDBC 的耦合、Servlet 臃肿问题 | JSP 只展示；Servlet 做请求调度；Service 做校验/事务；DAO 做 SQL；Database 统一连接 |
| 账号表拆分 | 教师与学生的账号是否放在同一张表 | `users` 只保存教师/管理员；`students` 保存学生档案和密码；`AuthService` 先查 users 再查 students |
| 角色约束 | `users.role` 是否需要 `STUDENT` | 不需要；学生角色由 `students` 表登录结果决定，避免两张表职责混淆 |
| 数据库脚本 | 是保留资源目录脚本还是单独复制到 `sql/` | 两处保留：应用启动执行 `src/main/resources/db/schema.sql`；仓库另放 `sql/init.sql`/`sql/schema.sql` 便于检查和手工执行 |
| 提交规范 | 初始提交信息过于笼统 | 后续提交使用 `docs:`、`fix:`、`chore:` 前缀，说明改动范围 |

## 7. 2026-12-29 第 1 版评语整改记录

- 对评语中“需求文档/架构文档/sql 被截断”的条目逐行核对：仓库文件实际包含完整 5 张表（users、classes、students、courses、scores）和全部类职责；为避免检查工具读取截断，补充了表结束标记、F01-F09 映射和仓库文件核对表。
- 明确学生登录设计：`users` 只存教师/管理员，学生账号在 `students` 表；`AuthService` 先查 `users` 再查 `students`，学生角色为 `STUDENT`，因此 `users.role` 不需要 `STUDENT`。
- 补充 README 的 DEPLOY.md 链接、web.xml 索引、SQL 说明与 PROGRESS 时间线。
- 本次整改的代码改动由人工逐项核对后提交，提交信息使用 `docs:` / `fix:` 前缀。


## 8. 2026-12-30 第 2 版评语整改

- **ScoreService**：将原 `GradeService` 重命名为 `ScoreService`，保留全部成绩保存、统计、学生/课程校验逻辑；在 `ScoreDao` 增加 `getStudentScores()` 别名，文档中补充“核心方法与 DAO 对应关系”。
- **初始化数据**：依据 `DatabaseInitializer` 的相同规则生成 `sql/seed.sql`，并追加到 `sql/init.sql`，包含 3 个班级、30 名学生、5 门课程、117 条成绩，教师/学生默认密码 `123456`（BCrypt 哈希）。
- **文档核对**：评语提到的 `AuthFilter.java`、`HelloServlet.java`、`web.xml`、JSP 页面经仓库实际检查均存在（views 下 13 个 JSP）；在 README 增加“关键代码文件核对”表，便于检查工具定位。
- **部署文档**：补充 Tomcat 9 官方下载页、JDK/JAVA_HOME 检查命令和 Tomcat 实际 JDK 验证命令。
- **验证**：Maven 构建成功；后续需重新部署 WAR 并验证登录、权限隔离、成绩录入、学生查询闭环。


## 9. 2026-12-30 退出登录与过滤器顺序调整（答辩准备）

- 讨论 `/logout` 的 GET/POST：退出会改变 Session 状态，不应使用 GET；避免浏览器预取、`<img src="/logout">`、聊天工具抓链接等误触发。
- 代码调整：`LogoutServlet` 仅保留 POST 逻辑，GET 返回 405 + `Allow: POST`；页脚退出链接改为 POST 表单；`/logout` 仍在 `PUBLIC_PATHS` 中，保证未登录调用也能统一重定向。
- 过滤顺序：原先两个 `@WebFilter` 都映射 `/*`，Servlet 规范不保证注解顺序；改为在 `web.xml` 中显式声明 `EncodingFilter` → `AuthFilter`，避免编码与认证顺序不确定。
- 新增 `接口清单.md` 记录接口方法、角色要求、未登录访问 `/logout` 的行为与 GET/POST 安全原则。

## 10. 2026-12-30 第 2 版评语后的补充核对

- 评语称 `AuthFilter.java`、`HelloServlet.java`、`web.xml`、JSP 页面缺失；实际仓库中均存在（`views` 下共 13 个 JSP）。已在 README 的“关键代码文件核对”表中列出具体路径，便于检查工具定位。
- 评语称 `GradeService` 未实现：已将原 `GradeService` 重命名为 `ScoreService`，`ScoreDao` 增加 `getStudentScores()` 别名；构建通过。
- 评语称 `sql/init.sql` 缺少演示数据：已补充 3 班级/30 学生/5 课程/117 成绩，并新增 `sql/seed.sql` 与 `sql/README.md`。
