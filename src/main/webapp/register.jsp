<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>用户注册 - 博库书店</title>
    <style>
        body { font-family: Arial, sans-serif; display: flex; justify-content: center; align-items: center; height: 100vh; background-color: #f0f2f5; margin: 0; }
        .register-container { background: white; padding: 30px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); width: 320px; }
        h2 { text-align: center; color: #333; margin-top: 0; }
        .input-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; color: #666; }
        input[type="text"], input[type="password"] { width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 4px; box-sizing: border-box; }
        button { width: 100%; padding: 10px; background-color: #27ae60; color: white; border: none; border-radius: 4px; cursor: pointer; font-size: 16px; }
        button:hover { background-color: #219d54; }
    </style>
</head>
<body>
<div class="register-container">
    <h2>新用户注册</h2>

    <%-- 接收 Servlet 传回来的错误参数，展示红字提示 --%>
    <% if ("1".equals(request.getParameter("error"))) { %>
    <p style="color: #e74c3c; font-weight: bold; text-align: center; background: #fadbd8; padding: 8px; border-radius: 4px; font-size: 14px;">❌ 用户名已存在，请重试！</p>
    <% } %>

    <form action="RegisterServlet" method="post">
        <div class="input-group">
            <label>用户名：</label>
            <input type="text" name="username" placeholder="请输入用户名" required>
        </div>
        <div class="input-group">
            <label>密 码：</label>
            <input type="password" name="password" placeholder="请输入密码" required>
        </div>
        <button type="submit">注册并返回登录</button>
    </form>

    <p style="font-size: 12px; color: #64748b; text-align: center; margin-top: 15px;">
        点击注册即代表您已阅读并同意 <a href="terms.html" target="_blank" style="color:#007bff; text-decoration: none;">《服务条款与隐私协议》</a>
    </p>

    <p style="text-align: center; margin-top: 15px;"><a href="login.jsp" style="color:#007bff; text-decoration:none;">已有账号？立即登录</a></p>
</div>
</body>
</html>