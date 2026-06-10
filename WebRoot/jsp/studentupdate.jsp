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
    <title>修改学生信息</title>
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
        .card-body { padding: 28px; }

        .msg {
            padding: 12px 16px; border-radius: 10px; margin-bottom: 20px;
            font-size: 14px; font-weight: 500;
        }
        .msg-ok { background: #e8f8f0; color: #43e97b; }
        .msg-fail { background: #fff0f0; color: #f5576c; }

        .form-group { margin-bottom: 20px; }
        .form-group label {
            display: block; margin-bottom: 8px; color: #444;
            font-size: 14px; font-weight: 600;
        }
        .form-group input[type="text"],
        .form-group input[type="number"] {
            width: 100%; padding: 14px 16px; border: 1px solid #e8e8e8;
            border-radius: 10px; font-size: 14px; outline: none;
            transition: border-color 0.2s, box-shadow 0.2s;
            box-sizing: border-box;
        }
        .form-group input:focus {
            border-color: #667eea;
            box-shadow: 0 0 0 3px rgba(102,126,234,0.1);
        }
        .form-group input[disabled] {
            background: #f5f7fa; color: #999; cursor: not-allowed;
        }

        .radio-group { display: flex; gap: 20px; margin-top: 4px; }
        .radio-label {
            display: flex; align-items: center; gap: 8px; cursor: pointer;
            font-size: 14px; color: #555;
        }
        .radio-label input[type="radio"] {
            -webkit-appearance: none; appearance: none;
            width: 20px; height: 20px; border: 2px solid #d0d0d0;
            border-radius: 50%; outline: none; cursor: pointer;
            position: relative; transition: all 0.2s;
        }
        .radio-label input[type="radio"]:checked {
            border-color: #667eea;
        }
        .radio-label input[type="radio"]:checked::after {
            content: ''; position: absolute; top: 50%; left: 50%;
            transform: translate(-50%, -50%);
            width: 10px; height: 10px; border-radius: 50%;
            background: linear-gradient(135deg, #667eea, #764ba2);
        }

        .form-actions { display: flex; gap: 12px; margin-top: 28px; }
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
                <h3>修改学生信息</h3>
                <div class="breadcrumb">首页 / <a href="ListStudentServlet.do">学生管理</a> / 修改学生</div>
            </div>

            <div class="page-content">
                <div class="card">
                    <div class="card-header">
                        <h3>修改学生信息</h3>
                    </div>
                    <div class="card-body">
                        <% String msg = (String) request.getAttribute("msg"); %>
                        <% if (msg != null && !msg.isEmpty()) { %>
                        <div class="msg <%= msg.contains("成功") ? "msg-ok" : "msg-fail" %>"><%= msg %></div>
                        <% } %>
                        <form action="DoStudentServlet.do" method="post">
                            <input type="hidden" name="sno" value="<%= student.getSno() %>">
                            <div class="form-group">
                                <label>学号</label>
                                <input type="text" value="<%= student.getSno() %>" disabled>
                            </div>
                            <div class="form-group">
                                <label>姓名</label>
                                <input type="text" name="sname" value="<%= student.getSname() %>" required placeholder="请输入姓名">
                            </div>
                            <div class="form-group">
                                <label>性别</label>
                                <div class="radio-group">
                                    <label class="radio-label">
                                        <input type="radio" name="sgender" value="男" <%= "男".equals(student.getSgender()) ? "checked" : "" %>>
                                        男
                                    </label>
                                    <label class="radio-label">
                                        <input type="radio" name="sgender" value="女" <%= "女".equals(student.getSgender()) ? "checked" : "" %>>
                                        女
                                    </label>
                                </div>
                            </div>
                            <div class="form-group">
                                <label>年龄</label>
                                <input type="number" name="sage" value="<%= student.getSage() %>" required min="1" max="150" placeholder="请输入年龄">
                            </div>
                            <div class="form-group">
                                <label>专业</label>
                                <input type="text" name="smajor" value="<%= student.getSmajor() %>" required placeholder="请输入专业">
                            </div>
                            <div class="form-actions">
                                <button type="submit" class="btn btn-primary">
                                    <svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg>
                                    保存修改
                                </button>
                                <a href="ListStudentServlet.do" class="btn btn-secondary">
                                    <svg viewBox="0 0 24 24"><path d="M20 11H7.83l5.59-5.59L12 4l-8 8 8 8 1.41-1.41L7.83 13H20v-2z"/></svg>
                                    返回列表
                                </a>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
