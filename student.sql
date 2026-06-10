CREATE DATABASE IF NOT EXISTS students DEFAULT CHARSET=utf8;

USE students;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS student;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE student (
    sno VARCHAR(20) PRIMARY KEY COMMENT '学号',
    sname VARCHAR(50) NOT NULL COMMENT '姓名',
    sgender VARCHAR(4) NOT NULL COMMENT '性别',
    sage INT NOT NULL COMMENT '年龄',
    smajor VARCHAR(100) NOT NULL COMMENT '专业'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

INSERT INTO student (sno, sname, sgender, sage, smajor) VALUES ('2021001', '张三', '男', 20, '计算机科学与技术');
INSERT INTO student (sno, sname, sgender, sage, smajor) VALUES ('2021002', '李四', '女', 21, '软件工程');
INSERT INTO student (sno, sname, sgender, sage, smajor) VALUES ('2021003', '王五', '男', 19, '信息安全');
INSERT INTO student (sno, sname, sgender, sage, smajor) VALUES ('2021004', '赵六', '女', 22, '数据科学');
INSERT INTO student (sno, sname, sgender, sage, smajor) VALUES ('2021005', '孙七', '男', 20, '人工智能');
