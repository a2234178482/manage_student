<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="util.PageBean" %>
<%@ page import="entity.Student" %>
<%@ page import="java.util.List" %>
<%
    PageBean<Student> pageBean = (PageBean<Student>) request.getAttribute("pageBean");
    String keyword = (String) request.getAttribute("keyword");
    if (keyword == null) keyword = "";
    entity.Admin admin = (entity.Admin) session.getAttribute("admin");
%>
<!DOCTYPE html>
<html lang="zh">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>学生信息管理</title>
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

        .page-content { flex: 1; padding: 28px 32px; }

        .stats-row { display: grid; grid-template-columns: repeat(4, 1fr); gap: 20px; margin-bottom: 28px; }
        .stat-card {
            background: #fff; border-radius: 16px; padding: 24px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.04);
            display: flex; align-items: center; gap: 16px;
            transition: transform 0.2s;
        }
        .stat-card:hover { transform: translateY(-2px); }
        .stat-icon {
            width: 52px; height: 52px; border-radius: 14px;
            display: flex; align-items: center; justify-content: center;
        }
        .stat-icon svg { width: 24px; height: 24px; fill: #fff; }
        .stat-icon.blue { background: linear-gradient(135deg, #667eea, #764ba2); }
        .stat-icon.green { background: linear-gradient(135deg, #43e97b, #38f9d7); }
        .stat-icon.orange { background: linear-gradient(135deg, #fa709a, #fee140); }
        .stat-icon.purple { background: linear-gradient(135deg, #a18cd1, #fbc2eb); }
        .stat-info h4 { font-size: 24px; color: #1a1a3e; font-weight: 700; }
        .stat-info span { font-size: 13px; color: #999; }

        .card {
            background: #fff; border-radius: 16px;
            box-shadow: 0 2px 12px rgba(0,0,0,0.04);
            overflow: hidden;
        }
        .card-header {
            padding: 20px 24px; display: flex; align-items: center;
            justify-content: space-between; border-bottom: 1px solid #f0f0f0;
        }
        .card-header h3 { font-size: 16px; color: #1a1a3e; font-weight: 700; }
        .card-actions { display: flex; gap: 10px; align-items: center; }

        .search-box {
            display: flex; align-items: center;
            background: #f5f7fa; border-radius: 10px;
            padding: 0; overflow: hidden; border: 1px solid #e8e8e8;
        }
        .search-box input {
            border: none; background: transparent; padding: 10px 14px;
            font-size: 13px; outline: none; width: 200px; color: #333;
        }
        .search-box input::placeholder { color: #bbb; }
        .search-box button {
            background: linear-gradient(135deg, #667eea, #764ba2);
            border: none; color: #fff; padding: 10px 16px;
            cursor: pointer; font-size: 13px; transition: opacity 0.2s;
        }
        .search-box button:hover { opacity: 0.9; }

        .btn {
            padding: 10px 20px; border-radius: 10px; border: none;
            font-size: 13px; font-weight: 600; cursor: pointer;
            text-decoration: none; display: inline-flex;
            align-items: center; gap: 6px; transition: all 0.2s;
        }
        .btn svg { width: 16px; height: 16px; fill: currentColor; }
        .btn-primary {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: #fff; box-shadow: 0 4px 12px rgba(102,126,234,0.3);
        }
        .btn-primary:hover { transform: translateY(-1px); box-shadow: 0 6px 16px rgba(102,126,234,0.4); }
        .btn-success {
            background: linear-gradient(135deg, #43e97b, #38f9d7);
            color: #1a1a3e; box-shadow: 0 4px 12px rgba(67,233,123,0.3);
        }
        .btn-success:hover { transform: translateY(-1px); }

        table { width: 100%; border-collapse: collapse; }
        thead th {
            padding: 14px 16px; text-align: left; font-size: 12px;
            color: #999; font-weight: 600; text-transform: uppercase;
            letter-spacing: 0.5px; background: #fafbfc;
            border-bottom: 2px solid #f0f0f0;
        }
        tbody td {
            padding: 16px; font-size: 14px; color: #444;
            border-bottom: 1px solid #f5f5f5;
        }
        tbody tr:hover { background: #f8f9ff; }
        tbody tr:last-child td { border-bottom: none; }
        .sno-badge {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: #fff; padding: 4px 12px; border-radius: 6px;
            font-size: 12px; font-weight: 600;
        }
        .gender-badge {
            padding: 3px 10px; border-radius: 20px; font-size: 12px; font-weight: 600;
        }
        .gender-male { background: #e8f4fd; color: #2196f3; }
        .gender-female { background: #fce4ec; color: #e91e63; }
        .major-tag {
            background: #f0f0ff; color: #667eea; padding: 4px 12px;
            border-radius: 6px; font-size: 12px; font-weight: 500;
        }
        .op-btn {
            padding: 6px 14px; border-radius: 6px; border: none;
            font-size: 12px; font-weight: 600; cursor: pointer;
            text-decoration: none; display: inline-block;
            transition: all 0.2s; margin: 0 2px;
        }
        .op-view { background: #e8f4fd; color: #2196f3; }
        .op-view:hover { background: #2196f3; color: #fff; }
        .op-edit { background: #fff3e0; color: #ff9800; }
        .op-edit:hover { background: #ff9800; color: #fff; }
        .op-del { background: #fce4ec; color: #f44336; }
        .op-del:hover { background: #f44336; color: #fff; }

        .pagination {
            padding: 20px 24px; display: flex; align-items: center;
            justify-content: space-between; border-top: 1px solid #f0f0f0;
        }
        .page-info { font-size: 13px; color: #999; }
        .page-info strong { color: #667eea; }
        .page-btns { display: flex; gap: 6px; }
        .page-btns a, .page-btns span {
            padding: 8px 14px; border-radius: 8px; font-size: 13px;
            text-decoration: none; transition: all 0.2s; font-weight: 500;
        }
        .page-btns a {
            background: #f5f7fa; color: #667eea; border: 1px solid #e8e8e8;
        }
        .page-btns a:hover { background: #667eea; color: #fff; border-color: #667eea; }
        .page-btns a.disabled {
            pointer-events: none; opacity: 0.4; cursor: default;
        }
        .page-btns span.current {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: #fff; font-weight: 700;
        }
        .page-btns span.ellipsis { background: none; color: #999; }

        .empty-state {
            text-align: center; padding: 60px 20px; color: #ccc;
        }
        .empty-state svg { width: 64px; height: 64px; fill: #ddd; margin-bottom: 16px; }
        .empty-state p { font-size: 15px; }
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
                <h3>学生信息列表</h3>
                <div class="breadcrumb">首页 / <a href="ListStudentServlet.do">学生管理</a></div>
            </div>

            <div class="page-content">
                <div class="stats-row">
                    <div class="stat-card">
                        <div class="stat-icon blue"><svg viewBox="0 0 24 24"><path d="M16 11c1.66 0 2.99-1.34 2.99-3S17.66 5 16 5c-1.66 0-3 1.34-3 3s1.34 3 3 3zm-8 0c1.66 0 2.99-1.34 2.99-3S9.66 5 8 5C6.34 5 5 6.34 5 8s1.34 3 3 3zm0 2c-2.33 0-7 1.17-7 3.5V19h14v-2.5c0-2.33-4.67-3.5-7-3.5zm8 0c-.29 0-.62.02-.97.05 1.16.84 1.97 1.97 1.97 3.45V19h6v-2.5c0-2.33-4.67-3.5-7-3.5z"/></svg></div>
                        <div class="stat-info"><h4><%= pageBean.getTotalCount() %></h4><span>学生总数</span></div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon green"><svg viewBox="0 0 24 24"><path d="M9 16.17L4.83 12l-1.42 1.41L9 19 21 7l-1.41-1.41z"/></svg></div>
                        <div class="stat-info"><h4><%= pageBean.getTotalPage() %></h4><span>总页数</span></div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon orange"><svg viewBox="0 0 24 24"><path d="M3 13h8V3H3v10zm0 8h8v-6H3v6zm10 0h8V11h-8v10zm0-18v6h8V3h-8z"/></svg></div>
                        <div class="stat-info"><h4><%= pageBean.getCurrentPage() %></h4><span>当前页</span></div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon purple"><svg viewBox="0 0 24 24"><path d="M19 3H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h14c1.1 0 2-.9 2-2V5c0-1.1-.9-2-2-2zm-5 14H7v-2h7v2zm3-4H7v-2h10v2zm0-4H7V7h10v2z"/></svg></div>
                        <div class="stat-info"><h4><%= pageBean.getList().size() %></h4><span>本页记录</span></div>
                    </div>
                </div>

                <div class="card">
                    <div class="card-header">
                        <h3>学生信息</h3>
                        <div class="card-actions">
                            <form action="ListStudentServlet.do" method="post" style="display:flex;gap:10px;">
                                <div class="search-box">
                                    <input type="text" name="keyword" placeholder="搜索学号/姓名/专业..." value="<%= keyword %>">
                                    <button type="submit">搜索</button>
                                </div>
                            </form>
                            <a href="InsertStudentServlet.do" class="btn btn-primary">
                                <svg viewBox="0 0 24 24"><path d="M19 13h-6v6h-2v-6H5v-2h6V5h2v6h6v2z"/></svg>
                                新增
                            </a>
                            <a href="ImportStudentServlet.do" class="btn btn-success">
                                <svg viewBox="0 0 24 24"><path d="M19 9h-4V3H9v6H5l7 7 7-7zM5 18v2h14v-2H5z"/></svg>
                                导入
                            </a>
                        </div>
                    </div>

                    <% if (pageBean.getList().isEmpty()) { %>
                    <div class="empty-state">
                        <svg viewBox="0 0 24 24"><path d="M20 6h-8l-2-2H4c-1.1 0-1.99.9-1.99 2L2 18c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V8c0-1.1-.9-2-2-2zm0 12H4V8h16v10z"/></svg>
                        <p>暂无学生数据</p>
                    </div>
                    <% } else { %>
                    <table>
                        <thead>
                            <tr>
                                <th>学号</th>
                                <th>姓名</th>
                                <th>性别</th>
                                <th>年龄</th>
                                <th>专业</th>
                                <th style="text-align:center">操作</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Student s : pageBean.getList()) { %>
                            <tr>
                                <td><span class="sno-badge"><%= s.getSno() %></span></td>
                                <td><strong><%= s.getSname() %></strong></td>
                                <td><span class="gender-badge <%= "男".equals(s.getSgender()) ? "gender-male" : "gender-female" %>"><%= s.getSgender() %></span></td>
                                <td><%= s.getSage() %></td>
                                <td><span class="major-tag"><%= s.getSmajor() %></span></td>
                                <td style="text-align:center">
                                    <a href="ShowStudentServlet.do?sno=<%= s.getSno() %>" class="op-btn op-view">查看</a>
                                    <a href="UpStudentServlet.do?sno=<%= s.getSno() %>" class="op-btn op-edit">编辑</a>
                                    <a href="DeleteStudentServlet.do?sno=<%= s.getSno() %>" class="op-btn op-del" onclick="return confirm('确定要删除学生 <%= s.getSname() %> 的信息吗？')">删除</a>
                                </td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>

                    <div class="pagination">
                        <div class="page-info">
                            共 <strong><%= pageBean.getTotalCount() %></strong> 条记录，
                            第 <strong><%= pageBean.getCurrentPage() %></strong> / <strong><%= pageBean.getTotalPage() %></strong> 页
                        </div>
                        <div class="page-btns">
                            <% if (pageBean.hasPrevious()) { %>
                            <a href="ListStudentServlet.do?page=1<%= keyword.isEmpty() ? "" : "&keyword=" + java.net.URLEncoder.encode(keyword, "UTF-8") %>">首页</a>
                            <a href="ListStudentServlet.do?page=<%= pageBean.getCurrentPage() - 1 %><%= keyword.isEmpty() ? "" : "&keyword=" + java.net.URLEncoder.encode(keyword, "UTF-8") %>">上一页</a>
                            <% } else { %>
                            <a class="disabled">首页</a>
                            <a class="disabled">上一页</a>
                            <% } %>

                            <%
                                int start = Math.max(1, pageBean.getCurrentPage() - 2);
                                int end = Math.min(pageBean.getTotalPage(), pageBean.getCurrentPage() + 2);
                                for (int i = start; i <= end; i++) {
                                    String pageUrl = "ListStudentServlet.do?page=" + i + (keyword.isEmpty() ? "" : "&keyword=" + java.net.URLEncoder.encode(keyword, "UTF-8"));
                            %>
                            <% if (i == pageBean.getCurrentPage()) { %>
                            <span class="current"><%= i %></span>
                            <% } else { %>
                            <a href="<%= pageUrl %>"><%= i %></a>
                            <% } %>
                            <% } %>

                            <% if (pageBean.hasNext()) { %>
                            <a href="ListStudentServlet.do?page=<%= pageBean.getCurrentPage() + 1 %><%= keyword.isEmpty() ? "" : "&keyword=" + java.net.URLEncoder.encode(keyword, "UTF-8") %>">下一页</a>
                            <a href="ListStudentServlet.do?page=<%= pageBean.getTotalPage() %><%= keyword.isEmpty() ? "" : "&keyword=" + java.net.URLEncoder.encode(keyword, "UTF-8") %>">末页</a>
                            <% } else { %>
                            <a class="disabled">下一页</a>
                            <a class="disabled">末页</a>
                            <% } %>
                        </div>
                    </div>
                    <% } %>
                </div>
            </div>
        </div>
    </div>
</body>
</html>
