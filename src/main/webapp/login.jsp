<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>书店系统-登录</title>
    <style>
        body { font-family: Arial, sans-serif; display: flex; justify-content: center; align-items: center; height: 100vh; background-color: #f0f2f5; margin: 0; }
        .login-container { background: white; padding: 30px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); width: 320px; }
        h2 { text-align: center; color: #333; margin-top: 0; }
        .input-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; color: #666; }
        input[type="text"], input[type="password"] { width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 4px; box-sizing: border-box; }
        .error-msg { color: #e74c3c; background-color: #fceae9; padding: 8px; border-radius: 4px; font-size: 14px; margin-bottom: 15px; text-align: center; border: 1px solid #f5b0af; }
        .success-msg { color: #27ae60; background-color: #e8f5e9; padding: 8px; border-radius: 4px; font-size: 14px; margin-bottom: 15px; text-align: center; border: 1px solid #c8e6c9; }
        .remember-group { display: flex; align-items: center; font-size: 14px; color: #666; margin-bottom: 15px; }
        .remember-group input { margin-right: 8px; }
        button { width: 100%; padding: 10px; background-color: #007bff; color: white; border: none; border-radius: 4px; cursor: pointer; font-size: 16px; width: 100%; }
        button:hover { background-color: #0056b3; }
        .register-link { text-align: center; margin-top: 15px; font-size: 14px; }
        .register-link a { color: #007bff; text-decoration: none; font-weight: bold; }
        .register-link a:hover { text-decoration: underline; }

        /* 🌟 新增：欢迎页链接样式 */
        .welcome-link { text-align: center; margin-top: 20px; padding-top: 12px; border-top: 1px solid #eee; font-size: 13px; }
        .welcome-link a { color: #718096; text-decoration: none; }
        .welcome-link a:hover { color: #2d3748; text-decoration: underline; }
    </style>
</head>
<body>
<div class="login-container">
    <h2>图书管理系统登录</h2>

    <%-- --- 保留：判断是否有错误参数，并显示错误提示 --- --%>
    <%
        String error = request.getParameter("error");
        if ("1".equals(error)) {
    %>
    <div class="error-msg">用户名或密码错误，请重试</div>
    <%
        }
    %>

    <%-- --- 新增：判断是否刚注册成功，并显示成功提示 --- --%>
    <%
        String registered = request.getParameter("registered");
        if ("1".equals(registered)) {
    %>
    <div class="success-msg">注册成功！请使用新账号登录</div>
    <%
        }
    %>

    <form action="LoginServlet" method="post">
        <div class="input-group">
            <label>用户名：</label>
            <input type="text" name="username" placeholder="请输入用户名" required>
        </div>
        <div class="input-group">
            <label>密 码：</label>
            <input type="password" name="password" placeholder="请输入密码" required>
        </div>
        <div class="remember-group">
            <%-- 保留：name="remember" 对应 Servlet 中的自动登录勾选逻辑 --%>
            <input type="checkbox" name="remember" id="remember">
            <label for="remember" style="display: inline; margin: 0; cursor: pointer;">7天内自动登录</label>
        </div>
        <button type="submit">立即登录</button>
    </form>

    <%-- 🌟 新增：新用户注册入口超链接 --%>
    <div class="register-link">
        还没有账号？<a href="register.jsp">立即注册</a>
    </div>

    <div class="welcome-link">
        <a href="welcome.html">✨ 了解博库书店 (进入欢迎引导页)</a>
    </div>
</div>
</body>
</html>