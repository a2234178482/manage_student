<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    entity.Admin admin = (entity.Admin) session.getAttribute("admin");
%>
<!DOCTYPE html>
<html lang="zh">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Excel 批量导入</title>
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

        .info-box {
            background: #f0f0ff; border-radius: 12px; padding: 20px 24px;
            margin-bottom: 24px; border: 1px solid #e0e0ff;
        }
        .info-box h4 {
            color: #667eea; font-size: 14px; font-weight: 700;
            margin-bottom: 12px; display: flex; align-items: center; gap: 8px;
        }
        .info-box h4 svg { width: 18px; height: 18px; fill: #667eea; }
        .info-box .template-row {
            display: flex; gap: 0; margin-bottom: 8px;
        }
        .info-box .template-cell {
            flex: 1; padding: 8px 12px; font-size: 13px;
            font-weight: 600; color: #444; text-align: center;
            background: rgba(102,126,234,0.08);
            border: 1px solid rgba(102,126,234,0.12);
        }
        .info-box .template-cell:first-child { border-radius: 8px 0 0 8px; }
        .info-box .template-cell:last-child { border-radius: 0 8px 8px 0; }
        .info-box .template-hint {
            font-size: 12px; color: #999; margin-top: 4px;
        }

        .upload-area {
            border: 2px dashed #d0d0e8; border-radius: 14px; padding: 40px 24px;
            text-align: center; margin-bottom: 24px; background: #fafbff;
            transition: all 0.2s;
        }
        .upload-area:hover { border-color: #667eea; background: #f5f5ff; }
        .upload-area svg { width: 48px; height: 48px; fill: #667eea; margin-bottom: 12px; }
        .upload-area p { color: #888; font-size: 13px; margin-top: 8px; }
        .upload-area input[type="file"] {
            margin: 16px 0; font-size: 14px;
        }

        .form-actions { display: flex; gap: 12px; margin-top: 4px; }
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
                <a href="ListStudentServlet.do" class="nav-item">
                    <svg viewBox="0 0 24 24"><path d="M3 13h8V3H3v10zm0 8h8v-6H3v6zm10 0h8V11h-8v10zm0-18v6h8V3h-8z"/></svg>
                    学生列表
                </a>
                <a href="InsertStudentServlet.do" class="nav-item">
                    <svg viewBox="0 0 24 24"><path d="M15 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm-9-2V7H4v3H1v2h3v3h2v-3h3v-2H6zm9 4c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/></svg>
                    新增学生
                </a>
                <a href="ImportStudentServlet.do" class="nav-item active">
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
                <h3>Excel 批量导入</h3>
                <div class="breadcrumb">首页 / <a href="ListStudentServlet.do">学生管理</a> / Excel导入</div>
            </div>

            <div class="page-content">
                <div class="card">
                    <div class="card-header">
                        <h3>Excel 批量导入</h3>
                    </div>
                    <div class="card-body">
                        <% String msg = (String) request.getAttribute("msg"); %>
                        <% if (msg != null && !msg.isEmpty()) { %>
                        <div class="msg <%= msg.contains("成功") ? "msg-ok" : "msg-fail" %>"><%= msg %></div>
                        <% } %>

                        <div class="info-box">
                            <h4>
                                <svg viewBox="0 0 24 24"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 15h-2v-6h2v6zm0-8h-2V7h2v2z"/></svg>
                                模板格式要求
                            </h4>
                            <div class="template-row">
                                <div class="template-cell">学号</div>
                                <div class="template-cell">姓名</div>
                                <div class="template-cell">性别</div>
                                <div class="template-cell">年龄</div>
                                <div class="template-cell">专业</div>
                            </div>
                            <div class="template-hint">第1行为表头，第2行起为数据；支持 .xls 和 .xlsx 格式</div>
                        </div>

                        <form action="ImportStudentServlet.do" method="post" enctype="multipart/form-data">
                            <div class="upload-area">
                                <svg viewBox="0 0 24 24"><path d="M19.35 10.04C18.67 6.59 15.64 4 12 4 9.11 4 6.6 5.64 5.35 8.04 2.34 8.36 0 10.91 0 14c0 3.31 2.69 6 6 6h13c2.76 0 5-2.24 5-5 0-2.64-2.05-4.78-4.65-4.96zM14 13v4h-4v-4H7l5-5 5 5h-3z"/></svg>
                                <p>点击选择或拖拽 Excel 文件到此处</p>
                                <input type="file" name="excelFile" accept=".xls,.xlsx" required>
                                <p>仅支持 .xls / .xlsx 格式</p>
                            </div>
                            <div class="form-actions">
                                <button type="submit" class="btn btn-primary">
                                    <svg viewBox="0 0 24 24"><path d="M19 9h-4V3H9v6H5l7 7 7-7zM5 18v2h14v-2H5z"/></svg>
                                    开始导入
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
