-- 班级学生成绩管理系统 - MySQL 8 数据库初始化脚本
-- 先创建数据库，再执行建表语句
-- 本脚本包含 5 张表：users、classes、students、courses、scores，建表语句完整到 scores 表结束。
-- users 表只保存教师/管理员；学生账号在 students 表（student_no + password_hash），
-- 学生登录由 AuthService 先查 users、再查 students，因此 users.role 不包含 STUDENT。

CREATE DATABASE IF NOT EXISTS student_score
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

USE student_score;

-- 班级学生成绩管理系统 - MySQL 8 数据库结构
-- 由 DatabaseInitializer 在应用启动时自动执行

CREATE TABLE IF NOT EXISTS users (
    id            INT          NOT NULL AUTO_INCREMENT,
    username      VARCHAR(50)  NOT NULL,
    password_hash VARCHAR(100) NOT NULL,
    display_name  VARCHAR(50)  NOT NULL,
    role          VARCHAR(20)  NOT NULL,
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_users_username (username),
    CONSTRAINT ck_users_role CHECK (role IN ('TEACHER', 'ADMIN'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS classes (
    id         INT         NOT NULL AUTO_INCREMENT,
    class_name VARCHAR(60) NOT NULL,
    grade_year INT         NOT NULL,
    major      VARCHAR(80) NOT NULL,
    advisor    VARCHAR(50),
    PRIMARY KEY (id),
    UNIQUE KEY uk_classes_name (class_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS students (
    id            INT          NOT NULL AUTO_INCREMENT,
    student_no    VARCHAR(20)  NOT NULL,
    name          VARCHAR(50)  NOT NULL,
    gender        VARCHAR(10)  NOT NULL DEFAULT '男',
    class_id      INT          NOT NULL,
    phone         VARCHAR(20),
    password_hash VARCHAR(100) NOT NULL,
    status        TINYINT      NOT NULL DEFAULT 1,
    created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_students_no (student_no),
    KEY idx_students_class (class_id),
    CONSTRAINT fk_students_class FOREIGN KEY (class_id) REFERENCES classes (id),
    CONSTRAINT ck_students_gender CHECK (gender IN ('男', '女')),
    CONSTRAINT ck_students_status CHECK (status IN (0, 1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS courses (
    id           INT          NOT NULL AUTO_INCREMENT,
    course_code  VARCHAR(20)  NOT NULL,
    course_name  VARCHAR(80)  NOT NULL,
    credit       DECIMAL(3,1) NOT NULL,
    teacher_name VARCHAR(50)  NOT NULL,
    semester     VARCHAR(30)  NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_courses_code (course_code),
    CONSTRAINT ck_courses_credit CHECK (credit > 0 AND credit <= 20)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS scores (
    id         INT          NOT NULL AUTO_INCREMENT,
    student_id INT          NOT NULL,
    course_id  INT          NOT NULL,
    score      DECIMAL(4,1) NOT NULL,
    entered_by INT,
    updated_at TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_scores_student_course (student_id, course_id),
    KEY idx_scores_course (course_id),
    KEY idx_scores_student (student_id),
    CONSTRAINT fk_scores_student FOREIGN KEY (student_id) REFERENCES students (id) ON DELETE CASCADE,
    CONSTRAINT fk_scores_course FOREIGN KEY (course_id) REFERENCES courses (id) ON DELETE CASCADE,
    CONSTRAINT fk_scores_user FOREIGN KEY (entered_by) REFERENCES users (id) ON DELETE SET NULL,
    CONSTRAINT ck_scores_value CHECK (score >= 0 AND score <= 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ===== 演示数据（与 DatabaseInitializer 的初始化规则一致） =====
-- 账号/密码：教师 teacher / 123456；学生学号（如 2024010101）/ 123456
-- 3 个班级、30 名学生、5 门课程、117 条成绩（与 README 描述一致）
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

INSERT IGNORE INTO users (id, username, password_hash, display_name, role) VALUES
(1, 'teacher', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', '王强老师', 'TEACHER');

INSERT IGNORE INTO classes (id, class_name, grade_year, major, advisor) VALUES
(1, '软件工程2401班', 2024, '软件工程', '王强'),
(2, '计算机科学2401班', 2024, '计算机科学与技术', '刘敏'),
(3, '数据科学2401班', 2024, '数据科学与大数据技术', '陈立');

INSERT IGNORE INTO students (id, student_no, name, gender, class_id, phone, password_hash, status) VALUES
(1, '2024010101', '张子轩', '男', 1, '13800000001', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(2, '2024010102', '李梦琪', '女', 1, '13800000002', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(3, '2024010103', '王浩然', '男', 1, '13800000003', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(4, '2024010104', '刘雨桐', '女', 1, '13800000004', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(5, '2024010105', '陈嘉豪', '男', 1, '13800000005', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(6, '2024010106', '杨若曦', '女', 1, '13800000006', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(7, '2024010107', '赵宇辰', '男', 1, '13800000007', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(8, '2024010108', '黄思涵', '女', 1, '13800000008', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(9, '2024010109', '周俊杰', '男', 1, '13800000009', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(10, '2024010110', '吴静怡', '女', 1, '13800000010', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(11, '2024010201', '徐一鸣', '男', 2, '13800000101', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(12, '2024010202', '孙晓彤', '女', 2, '13800000102', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(13, '2024010203', '朱天宇', '男', 2, '13800000103', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(14, '2024010204', '胡佳宁', '女', 2, '13800000104', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(15, '2024010205', '高文博', '男', 2, '13800000105', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(16, '2024010206', '林可欣', '女', 2, '13800000106', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(17, '2024010207', '何嘉诚', '男', 2, '13800000107', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(18, '2024010208', '郭诗雅', '女', 2, '13800000108', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(19, '2024010209', '马泽宇', '男', 2, '13800000109', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(20, '2024010210', '罗雨欣', '女', 2, '13800000110', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(21, '2024010301', '梁子涵', '男', 3, '13800000201', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(22, '2024010302', '宋依诺', '女', 3, '13800000202', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(23, '2024010303', '唐俊熙', '男', 3, '13800000203', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(24, '2024010304', '许若彤', '女', 3, '13800000204', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(25, '2024010305', '韩明轩', '男', 3, '13800000205', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(26, '2024010306', '邓雅琪', '女', 3, '13800000206', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(27, '2024010307', '曹宇航', '男', 3, '13800000207', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(28, '2024010308', '彭思妍', '女', 3, '13800000208', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(29, '2024010309', '曾皓然', '男', 3, '13800000209', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1),
(30, '2024010310', '谢欣悦', '女', 3, '13800000210', '$2a$10$eMsAHTAStLoSuwXYmCcMY.4fQuwMSMg2c88qwfpy9wJNG8LnUvJXm', 1);

INSERT IGNORE INTO courses (id, course_code, course_name, credit, teacher_name, semester) VALUES
(1, 'MATH101', '高等数学', 4.0, '李建国', '2026-2027-1'),
(2, 'ENG101', '大学英语', 3.0, '周敏', '2026-2027-1'),
(3, 'CS201', 'Java 程序设计', 4.0, '王强', '2026-2027-1'),
(4, 'CS202', '数据结构', 4.0, '陈立', '2026-2027-1'),
(5, 'CS301', '数据库原理', 3.5, '赵芳', '2026-2027-1');

INSERT IGNORE INTO scores (student_id, course_id, score, entered_by, updated_at) VALUES
(1, 1, 64.9, 1, '2026-12-20 10:00:00'),
(1, 2, 58.9, 1, '2026-12-20 10:00:00'),
(1, 3, 63.4, 1, '2026-12-20 10:00:00'),
(1, 4, 52.5, 1, '2026-12-20 10:00:00'),
(1, 5, 59.8, 1, '2026-12-20 10:00:00'),
(2, 1, 89.4, 1, '2026-12-20 10:00:00'),
(2, 2, 91.5, 1, '2026-12-20 10:00:00'),
(2, 3, 96.4, 1, '2026-12-20 10:00:00'),
(2, 4, 75.7, 1, '2026-12-20 10:00:00'),
(2, 5, 76.9, 1, '2026-12-20 10:00:00'),
(3, 1, 100.0, 1, '2026-12-20 10:00:00'),
(3, 2, 85.0, 1, '2026-12-20 10:00:00'),
(3, 3, 93.2, 1, '2026-12-20 10:00:00'),
(3, 4, 95.7, 1, '2026-12-20 10:00:00'),
(4, 1, 76.8, 1, '2026-12-20 10:00:00'),
(4, 2, 60.7, 1, '2026-12-20 10:00:00'),
(4, 3, 73.6, 1, '2026-12-20 10:00:00'),
(4, 4, 65.7, 1, '2026-12-20 10:00:00'),
(4, 5, 72.5, 1, '2026-12-20 10:00:00'),
(5, 1, 93.0, 1, '2026-12-20 10:00:00'),
(5, 2, 97.2, 1, '2026-12-20 10:00:00'),
(5, 3, 88.0, 1, '2026-12-20 10:00:00'),
(5, 4, 88.0, 1, '2026-12-20 10:00:00'),
(5, 5, 93.0, 1, '2026-12-20 10:00:00'),
(6, 1, 97.7, 1, '2026-12-20 10:00:00'),
(6, 2, 83.5, 1, '2026-12-20 10:00:00'),
(6, 3, 81.5, 1, '2026-12-20 10:00:00'),
(6, 4, 82.4, 1, '2026-12-20 10:00:00'),
(6, 5, 90.6, 1, '2026-12-20 10:00:00'),
(7, 1, 90.4, 1, '2026-12-20 10:00:00'),
(7, 2, 86.5, 1, '2026-12-20 10:00:00'),
(7, 3, 79.6, 1, '2026-12-20 10:00:00'),
(7, 4, 85.8, 1, '2026-12-20 10:00:00'),
(7, 5, 75.6, 1, '2026-12-20 10:00:00'),
(8, 1, 91.0, 1, '2026-12-20 10:00:00'),
(8, 2, 85.3, 1, '2026-12-20 10:00:00'),
(8, 3, 87.6, 1, '2026-12-20 10:00:00'),
(8, 4, 86.2, 1, '2026-12-20 10:00:00'),
(9, 1, 79.3, 1, '2026-12-20 10:00:00'),
(9, 2, 79.8, 1, '2026-12-20 10:00:00'),
(9, 3, 63.9, 1, '2026-12-20 10:00:00'),
(9, 4, 58.7, 1, '2026-12-20 10:00:00'),
(9, 5, 64.7, 1, '2026-12-20 10:00:00'),
(10, 1, 59.4, 1, '2026-12-20 10:00:00'),
(10, 2, 46.1, 1, '2026-12-20 10:00:00'),
(10, 3, 54.7, 1, '2026-12-20 10:00:00'),
(10, 4, 48.2, 1, '2026-12-20 10:00:00'),
(10, 5, 51.5, 1, '2026-12-20 10:00:00'),
(11, 1, 87.8, 1, '2026-12-20 10:00:00'),
(11, 2, 83.1, 1, '2026-12-20 10:00:00'),
(11, 3, 94.7, 1, '2026-12-20 10:00:00'),
(11, 4, 93.5, 1, '2026-12-20 10:00:00'),
(12, 1, 99.6, 1, '2026-12-20 10:00:00'),
(12, 2, 85.5, 1, '2026-12-20 10:00:00'),
(12, 3, 89.6, 1, '2026-12-20 10:00:00'),
(12, 4, 76.3, 1, '2026-12-20 10:00:00'),
(13, 1, 77.9, 1, '2026-12-20 10:00:00'),
(13, 2, 72.3, 1, '2026-12-20 10:00:00'),
(13, 3, 68.9, 1, '2026-12-20 10:00:00'),
(13, 4, 73.4, 1, '2026-12-20 10:00:00'),
(14, 1, 70.5, 1, '2026-12-20 10:00:00'),
(14, 2, 86.6, 1, '2026-12-20 10:00:00'),
(14, 3, 66.9, 1, '2026-12-20 10:00:00'),
(14, 4, 75.0, 1, '2026-12-20 10:00:00'),
(15, 1, 71.0, 1, '2026-12-20 10:00:00'),
(15, 2, 78.8, 1, '2026-12-20 10:00:00'),
(15, 3, 66.8, 1, '2026-12-20 10:00:00'),
(15, 4, 64.8, 1, '2026-12-20 10:00:00'),
(16, 1, 84.4, 1, '2026-12-20 10:00:00'),
(16, 2, 82.0, 1, '2026-12-20 10:00:00'),
(16, 3, 74.7, 1, '2026-12-20 10:00:00'),
(16, 4, 75.4, 1, '2026-12-20 10:00:00'),
(17, 1, 76.4, 1, '2026-12-20 10:00:00'),
(17, 2, 74.3, 1, '2026-12-20 10:00:00'),
(17, 3, 63.7, 1, '2026-12-20 10:00:00'),
(17, 4, 60.8, 1, '2026-12-20 10:00:00'),
(18, 1, 92.1, 1, '2026-12-20 10:00:00'),
(18, 2, 90.6, 1, '2026-12-20 10:00:00'),
(18, 3, 85.6, 1, '2026-12-20 10:00:00'),
(18, 4, 82.4, 1, '2026-12-20 10:00:00'),
(19, 1, 80.2, 1, '2026-12-20 10:00:00'),
(19, 2, 74.9, 1, '2026-12-20 10:00:00'),
(19, 3, 71.6, 1, '2026-12-20 10:00:00'),
(19, 4, 64.7, 1, '2026-12-20 10:00:00'),
(20, 1, 80.3, 1, '2026-12-20 10:00:00'),
(20, 2, 67.3, 1, '2026-12-20 10:00:00'),
(20, 3, 64.0, 1, '2026-12-20 10:00:00'),
(21, 1, 81.0, 1, '2026-12-20 10:00:00'),
(21, 2, 87.2, 1, '2026-12-20 10:00:00'),
(21, 3, 79.8, 1, '2026-12-20 10:00:00'),
(22, 1, 79.9, 1, '2026-12-20 10:00:00'),
(22, 2, 73.7, 1, '2026-12-20 10:00:00'),
(22, 3, 65.7, 1, '2026-12-20 10:00:00'),
(23, 1, 78.2, 1, '2026-12-20 10:00:00'),
(23, 2, 77.1, 1, '2026-12-20 10:00:00'),
(23, 3, 65.8, 1, '2026-12-20 10:00:00'),
(24, 1, 81.4, 1, '2026-12-20 10:00:00'),
(24, 2, 85.4, 1, '2026-12-20 10:00:00'),
(24, 3, 95.3, 1, '2026-12-20 10:00:00'),
(25, 1, 65.6, 1, '2026-12-20 10:00:00'),
(25, 2, 68.3, 1, '2026-12-20 10:00:00'),
(25, 3, 63.6, 1, '2026-12-20 10:00:00'),
(26, 1, 71.4, 1, '2026-12-20 10:00:00'),
(26, 2, 75.0, 1, '2026-12-20 10:00:00'),
(26, 3, 67.1, 1, '2026-12-20 10:00:00'),
(27, 1, 79.8, 1, '2026-12-20 10:00:00'),
(27, 2, 80.0, 1, '2026-12-20 10:00:00'),
(27, 3, 61.3, 1, '2026-12-20 10:00:00'),
(28, 1, 72.8, 1, '2026-12-20 10:00:00'),
(28, 2, 61.4, 1, '2026-12-20 10:00:00'),
(28, 3, 60.5, 1, '2026-12-20 10:00:00'),
(29, 1, 88.5, 1, '2026-12-20 10:00:00'),
(29, 2, 80.0, 1, '2026-12-20 10:00:00'),
(29, 3, 81.6, 1, '2026-12-20 10:00:00'),
(30, 1, 80.6, 1, '2026-12-20 10:00:00'),
(30, 2, 98.9, 1, '2026-12-20 10:00:00'),
(30, 3, 82.8, 1, '2026-12-20 10:00:00');

SET FOREIGN_KEY_CHECKS = 1;

-- 演示数据结束：3 个班级、30 名学生、5 门课程、117 条成绩。

-- 建表脚本结束：users、classes、students、courses、scores 5 张表及演示数据均已包含。
