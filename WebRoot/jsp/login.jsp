<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>管理员登录 - 学生管理系统</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, #0c0c1d 0%, #1a1a3e 30%, #2d1b69 60%, #1a1a3e 100%);
            font-family: 'Segoe UI', 'Microsoft YaHei', sans-serif;
            overflow: hidden;
        }
        .particles {
            position: fixed; top: 0; left: 0; width: 100%; height: 100%;
            pointer-events: none; z-index: 0;
        }
        .particle {
            position: absolute; border-radius: 50%;
            background: rgba(255,255,255,0.1);
            animation: floatUp linear infinite;
        }
        @keyframes floatUp {
            0% { transform: translateY(100vh) scale(0); opacity: 0; }
            10% { opacity: 1; }
            90% { opacity: 1; }
            100% { transform: translateY(-10vh) scale(1); opacity: 0; }
        }
        .login-container {
            position: relative; z-index: 1;
            width: 440px; padding: 50px 40px;
            background: rgba(255,255,255,0.05);
            backdrop-filter: blur(20px);
            border-radius: 24px;
            border: 1px solid rgba(255,255,255,0.1);
            box-shadow: 0 25px 60px rgba(0,0,0,0.5), inset 0 1px 0 rgba(255,255,255,0.1);
        }
        .login-header {
            text-align: center; margin-bottom: 40px;
        }
        .login-icon {
            width: 72px; height: 72px; margin: 0 auto 20px;
            background: linear-gradient(135deg, #667eea, #764ba2);
            border-radius: 20px; display: flex; align-items: center; justify-content: center;
            box-shadow: 0 10px 30px rgba(102,126,234,0.4);
        }
        .login-icon svg { width: 36px; height: 36px; fill: white; }
        .login-header h1 {
            color: #fff; font-size: 24px; font-weight: 700;
            letter-spacing: 1px; margin-bottom: 8px;
        }
        .login-header p { color: rgba(255,255,255,0.5); font-size: 14px; }
        .form-group {
            margin-bottom: 24px; position: relative;
        }
        .form-group label {
            display: block; color: rgba(255,255,255,0.7);
            font-size: 13px; margin-bottom: 8px; font-weight: 500;
        }
        .input-wrapper {
            position: relative;
        }
        .input-wrapper svg {
            position: absolute; left: 16px; top: 50%; transform: translateY(-50%);
            width: 18px; height: 18px; fill: rgba(255,255,255,0.3);
        }
        .form-group input {
            width: 100%; padding: 14px 16px 14px 48px;
            background: rgba(255,255,255,0.06);
            border: 1px solid rgba(255,255,255,0.1);
            border-radius: 12px; color: #fff; font-size: 15px;
            transition: all 0.3s; outline: none;
        }
        .form-group input:focus {
            border-color: #667eea;
            background: rgba(255,255,255,0.1);
            box-shadow: 0 0 0 3px rgba(102,126,234,0.2);
        }
        .form-group input::placeholder { color: rgba(255,255,255,0.25); }
        .login-btn {
            width: 100%; padding: 16px;
            background: linear-gradient(135deg, #667eea, #764ba2);
            border: none; border-radius: 12px;
            color: #fff; font-size: 16px; font-weight: 600;
            cursor: pointer; transition: all 0.3s;
            letter-spacing: 1px; margin-top: 8px;
        }
        .login-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 30px rgba(102,126,234,0.5);
        }
        .login-btn:active { transform: translateY(0); }
        .error-msg {
            background: rgba(245,87,108,0.15);
            border: 1px solid rgba(245,87,108,0.3);
            color: #f5576c; padding: 12px 16px;
            border-radius: 10px; font-size: 13px;
            margin-bottom: 20px; text-align: center;
        }
        .footer-text {
            text-align: center; margin-top: 30px;
            color: rgba(255,255,255,0.3); font-size: 12px;
        }
    </style>
</head>
<body>
    <div class="particles" id="particles"></div>
    <div class="login-container">
        <div class="login-header">
            <div class="login-icon">
                <svg viewBox="0 0 24 24"><path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/></svg>
            </div>
            <h1>学生管理系统</h1>
            <p>Student Management System</p>
        </div>

        <% String error = (String) request.getAttribute("error"); %>
        <% if (error != null) { %>
        <div class="error-msg"><%= error %></div>
        <% } %>

        <form action="LoginServlet.do" method="post">
            <div class="form-group">
                <label>用户名</label>
                <div class="input-wrapper">
                    <svg viewBox="0 0 24 24"><path d="M12 12c2.21 0 4-1.79 4-4s-1.79-4-4-4-4 1.79-4 4 1.79 4 4 4zm0 2c-2.67 0-8 1.34-8 4v2h16v-2c0-2.66-5.33-4-8-4z"/></svg>
                    <input type="text" name="username" placeholder="请输入管理员账号" value="<%= request.getAttribute("username") != null ? request.getAttribute("username") : "" %>" required>
                </div>
            </div>
            <div class="form-group">
                <label>密码</label>
                <div class="input-wrapper">
                    <svg viewBox="0 0 24 24"><path d="M18 8h-1V6c0-2.76-2.24-5-5-5S7 3.24 7 6v2H6c-1.1 0-2 .9-2 2v10c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V10c0-1.1-.9-2-2-2zm-6 9c-1.1 0-2-.9-2-2s.9-2 2-2 2 .9 2 2-.9 2-2 2zm3.1-9H8.9V6c0-1.71 1.39-3.1 3.1-3.1 1.71 0 3.1 1.39 3.1 3.1v2z"/></svg>
                    <input type="password" name="password" placeholder="请输入密码" required>
                </div>
            </div>
            <button type="submit" class="login-btn">登 录</button>
        </form>
        <div class="footer-text">默认账号: admin / 密码: admin123</div>
    </div>

    <script>
        var container = document.getElementById('particles');
        for (var i = 0; i < 30; i++) {
            var p = document.createElement('div');
            p.className = 'particle';
            var size = Math.random() * 6 + 2;
            p.style.width = size + 'px';
            p.style.height = size + 'px';
            p.style.left = Math.random() * 100 + '%';
            p.style.animationDuration = (Math.random() * 10 + 8) + 's';
            p.style.animationDelay = (Math.random() * 10) + 's';
            container.appendChild(p);
        }
    </script>
</body>
</html>
