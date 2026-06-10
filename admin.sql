USE students;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS admin;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE admin (
    id INT PRIMARY KEY AUTO_INCREMENT COMMENT '管理员ID',
    username VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名',
    password VARCHAR(64) NOT NULL COMMENT '密码(MD5+Salt)',
    salt VARCHAR(32) NOT NULL COMMENT '盐值',
    realname VARCHAR(50) COMMENT '真实姓名',
    role VARCHAR(20) NOT NULL DEFAULT 'admin' COMMENT '角色',
    last_login DATETIME COMMENT '最后登录时间',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

INSERT INTO admin (username, password, salt, realname, role) VALUES
('admin', '158227bc12d3c36ebb38d392b79def10', 'sK8mP2xQ', '管理员', 'superadmin'),
('teacher1', 'd88a228173b9683b0fb7310a9abf51ff', 'Tm5nR7wZ', '张老师', 'admin');
