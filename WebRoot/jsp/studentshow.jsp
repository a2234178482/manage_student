<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="entity.Student" %>
<%
    entity.Admin admin = (entity.Admin) session.getAttribute("admin");
    Student student = (Student) request.getAttribute("student");
    if (student == null) {
        response.sendRedirect("ListStudentServlet.do");
        return;
    }
%>
<!DOCTYPE html>
<html lang="zh">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>学生详细信息</title>
    <link rel="stylesheet" href="../css/style.css">
    <style>
        .main-wrapper { display: flex; min-height: 100vh; }
        .sidebar {
            width: 260px; background: linear-gradient(180deg, #1a1a3e 0%, #2d1b69 100%);
            padding: 0; flex-shrink: 0; display: flex; flex-direction: column;
            box-shadow: 4px 0 20px rgba(0,0,0,0.3);
        }
        .sidebar-header {
            padding: 30px 24px 20px; border-bottom: 1px solid rgba(255,255,255,0.08);
        }
        .sidebar-header h2 { color: #fff; font-size: 18px; font-weight: 700; margin-bottom: 4px; }
        .sidebar-header p { color: rgba(255,255,255,0.4); font-size: 12px; }
        .sidebar-user {
            padding: 20px 24px; display: flex; align-items: center; gap: 12px;
            border-bottom: 1px solid rgba(255,255,255,0.08);
        }
        .sidebar-avatar {
            width: 42px; height: 42px; border-radius: 12px;
            overflow: hidden; flex-shrink: 0;
        }
        .sidebar-avatar img { width: 100%; height: 100%; object-fit: cover; }
        .sidebar-userinfo h4 { color: #fff; font-size: 14px; font-weight: 600; }
        .sidebar-userinfo span { color: rgba(255,255,255,0.4); font-size: 11px; }
        .sidebar-nav { padding: 16px 12px; flex: 1; }
        .nav-item {
            display: flex; align-items: center; gap: 12px;
            padding: 12px 16px; border-radius: 10px;
            color: rgba(255,255,255,0.6); font-size: 14px;
            text-decoration: none; transition: all 0.2s; margin-bottom: 4px;
        }
        .nav-item:hover { background: rgba(255,255,255,0.08); color: #fff; }
        .nav-item.active {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: #fff; font-weight: 600;
            box-shadow: 0 4px 15px rgba(102,126,234,0.4);
        }
        .nav-item svg { width: 20px; height: 20px; fill: currentColor; }
        .sidebar-footer {
            padding: 16px 12px; border-top: 1px solid rgba(255,255,255,0.08);
        }
        .nav-logout { color: rgba(255,255,255,0.4); }
        .nav-logout:hover { color: #f5576c; background: rgba(245,87,108,0.1); }

        .content-area { flex: 1; display: flex; flex-direction: column; background: #f5f7fa; }
        .top-bar {
            background: #fff; padding: 16px 32px;
            display: flex; align-items: center; justify-content: space-between;
            box-shadow: 0 1px 3px rgba(0,0,0,0.06);
        }
        .top-bar h3 { font-size: 18px; color: #1a1a3e; font-weight: 700; }
        .breadcrumb { font-size: 13px; color: #999; }
        .breadcrumb a { color: #667eea; text-decoration: none; }

        .page-content { flex: 1; padding: 28px 32px; display: flex; justify-content: center; align-items: flex-start; }

        .card {
            background: #fff; border-radius: 16px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.04);
            overflow: hidden; width: 100%; max-width: 640px;
        }
        .card-header {
            padding: 24px 28px; border-bottom: 1px solid #f0f0f0;
        }
        .card-header h3 { font-size: 18px; color: #1a1a3e; font-weight: 700; }
        .card-body { padding: 32px 28px; }

        .detail-row {
            display: flex; align-items: center; padding: 18px 0;
            border-bottom: 1px solid #f5f5f5;
        }
        .detail-row:last-child { border-bottom: none; }
        .detail-label {
            width: 80px; font-size: 14px; color: #999; font-weight: 500;
            flex-shrink: 0;
        }
        .detail-value {
            font-size: 15px; color: #333; font-weight: 500;
        }

        .sno-badge {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: #fff; padding: 6px 16px; border-radius: 8px;
            font-size: 14px; font-weight: 600;
        }
        .gender-badge {
            padding: 5px 14px; border-radius: 20px; font-size: 13px; font-weight: 600;
            display: inline-block;
        }
        .gender-male { background: #e8f4fd; color: #2196f3; }
        .gender-female { background: #fce4ec; color: #e91e63; }
        .major-tag {
            background: #f0f0ff; color: #667eea; padding: 6px 16px;
            border-radius: 8px; font-size: 13px; font-weight: 600;
            display: inline-block;
        }
        .age-value {
            font-size: 20px; color: #1a1a3e; font-weight: 700;
        }
        .age-unit { font-size: 13px; color: #999; margin-left: 4px; }

        .detail-actions {
            display: flex; gap: 12px; margin-top: 32px; padding-top: 24px;
            border-top: 1px solid #f0f0f0;
        }
        .btn {
            padding: 12px 28px; border-radius: 10px; border: none;
            font-size: 14px; font-weight: 600; cursor: pointer;
            text-decoration: none; display: inline-flex;
            align-items: center; gap: 6px; transition: all 0.2s;
        }
        .btn svg { width: 16px; height: 16px; fill: currentColor; }
        .btn-primary {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: #fff; box-shadow: 0 4px 12px rgba(102,126,234,0.3);
        }
        .btn-primary:hover { transform: translateY(-1px); box-shadow: 0 6px 16px rgba(102,126,234,0.4); }
        .btn-secondary {
            background: #f5f7fa; color: #667eea; border: 1px solid #e8e8e8;
        }
        .btn-secondary:hover { background: #eef0f5; }
    </style>
</head>
<body>
    <div class="main-wrapper">
        <aside class="sidebar">
            <div class="sidebar-header">
                <h2>学生管理系统</h2>
                <p>Student Management</p>
            </div>
            <div class="sidebar-user">
                <div class="sidebar-avatar"><img src="https://www.70wn.com/d/file/literary/Mobile_9_3/2022-10-24/21e0758c3e459ac5a7cb81da6ed5c120.jpg" alt="avatar"></div>
                <div class="sidebar-userinfo">
                    <h4><%= admin != null ? admin.getRealname() : "管理员" %></h4>
                    <span><%= admin != null ? admin.getRole() : "" %></span>
                </div>
            </div>
            <nav class="sidebar-nav">
                <a href="ListStudentServlet.do" class="nav-item active">
                    <svg viewBox="0 0 24 24"><path d="M3 13h8V3H3v10zm0 8h8v-6H3v6zm10 0h8V11h-8v10zm0-18v6h8V3h-8z"/></svg>
                    学生列表
                </a>
                <a href="InsertStudentServlet.do" class="nav-item">
                    <svg viewBox="0 0 24 24"><path d="M15 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm-9-2V7H4v3H1v2h3v3h2v-3h3v-2H6zm9 4c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/></svg>
                    新增学生
                </a>
                <a href="ImportStudentServlet.do" class="nav-item">
                    <svg viewBox="0 0 24 24"><path d="M19 9h-4V3H9v6H5l7 7 7-7zM5 18v2h14v-2H5z"/></svg>
                    Excel 导入
                </a>
            </nav>
            <div class="sidebar-footer">
                <a href="LogoutServlet.do" class="nav-item nav-logout">
                    <svg viewBox="0 0 24 24"><path d="M17 7l-1.41 1.41L18.17 11H8v2h10.17l-2.58 2.58L17 17l5-5zM4 5h8V3H4c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h8v-2H4V5z"/></svg>
                    退出登录
                </a>
            </div>
        </aside>

        <div class="content-area">
            <div class="top-bar">
                <h3>学生详细信息</h3>
                <div class="breadcrumb">首页 / <a href="ListStudentServlet.do">学生管理</a> / 学生详情</div>
            </div>

            <div class="page-content">
                <div class="card">
                    <div class="card-header">
                        <h3>学生详细信息</h3>
                    </div>
                    <div class="card-body">
                        <div class="detail-row">
                            <div class="detail-label">学号</div>
                            <div class="detail-value">
                                <span class="sno-badge"><%= student.getSno() %></span>
                            </div>
                        </div>
                        <div class="detail-row">
                            <div class="detail-label">姓名</div>
                            <div class="detail-value"><%= student.getSname() %></div>
                        </div>
                        <div class="detail-row">
                            <div class="detail-label">性别</div>
                            <div class="detail-value">
                                <span class="gender-badge <%= "男".equals(student.getSgender()) ? "gender-male" : "gender-female" %>"><%= student.getSgender() %></span>
                            </div>
                        </div>
                        <div class="detail-row">
                            <div class="detail-label">年龄</div>
                            <div class="detail-value">
                                <span class="age-value"><%= student.getSage() %></span>
                                <span class="age-unit">岁</span>
                            </div>
                        </div>
                        <div class="detail-row">
                            <div class="detail-label">专业</div>
                            <div class="detail-value">
                                <span class="major-tag"><%= student.getSmajor() %></span>
                            </div>
                        </div>

                        <div class="detail-actions">
                            <a href="UpStudentServlet.do?sno=<%= student.getSno() %>" class="btn btn-primary">
                                <svg viewBox="0 0 24 24"><path d="M3 17.25V21h3.75L17.81 9.94l-3.75-3.75L3 17.25zM20.71 7.04c.39-.39.39-1.02 0-1.41l-2.34-2.34c-.39-.39-1.02-.39-1.41 0l-1.83 1.83 3.75 3.75 1.83-1.83z"/></svg>
                                编辑
                            </a>
                            <a href="ListStudentServlet.do" class="btn btn-secondary">
                                <svg viewBox="0 0 24 24"><path d="M20 11H7.83l5.59-5.59L12 4l-8 8 8 8 1.41-1.41L7.83 13H20v-2z"/></svg>
                                返回列表
                            </a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
