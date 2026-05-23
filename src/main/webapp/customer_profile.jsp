<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // 安全校验：防止未登录用户直接通过URL敲入访问
    String loginUser = (String) request.getAttribute("loginUser");
    String role = (String) session.getAttribute("role");
    if (loginUser == null || "admin".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>Boku Bookstore - 个人中心</title>
    <style>
        :root {
            --primary-color: #2c3e50;
            --accent-color: #3498db;
            --bg-color: #f8f9fa;
            --card-bg: #ffffff;
            --text-color: #333333;
            --border-color: #e0e0e0;
        }

        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Segoe UI', Arial, sans-serif; background-color: var(--bg-color); color: var(--text-color); display: flex; height: 100vh; overflow: hidden; }

        /* 侧边栏样式 - 与Admin高度一致 */
        .sidebar { width: 260px; background-color: var(--primary-color); color: white; display: flex; flex-direction: column; box-shadow: 4px 0 10px rgba(0,0,0,0.1); }
        .sidebar-header { padding: 30px 20px; text-align: center; border-bottom: 1px solid rgba(255,255,255,0.1); }
        .sidebar-header h2 { font-size: 20px; font-weight: 600; letter-spacing: 1px; }
        .sidebar-menu { list-style: none; padding: 20px 0; flex: 1; }
        .sidebar-menu li a { display: block; padding: 15px 25px; color: #ecf0f1; text-decoration: none; transition: all 0.3s; font-size: 15px; border-left: 4px solid transparent; }
        .sidebar-menu li a.active, .sidebar-menu li a:hover { background-color: rgba(255,255,255,0.05); border-left-color: var(--accent-color); color: white; }

        /* 主体内容区 */
        .main-content { flex: 1; display: flex; flex-direction: column; overflow-y: auto; }
        .top-bar { height: 70px; background: linear-gradient(135deg, #34495e, #2c3e50); padding: 0 40px; display: flex; align-items: center; justify-content: space-between; color: white; box-shadow: 0 2px 5px rgba(0,0,0,0.05); }
        .user-info { display: flex; align-items: center; gap: 20px; }
        .btn-home { padding: 8px 16px; background-color: var(--accent-color); color: white; text-decoration: none; border-radius: 4px; font-size: 14px; transition: background 0.2s; }
        .btn-home:hover { background-color: #2980b9; }

        /* 表单卡片美化 */
        .container { padding: 40px; max-width: 800px; width: 100%; margin: 0 auto; }
        .card { background-color: var(--card-bg); border-radius: 8px; box-shadow: 0 4px 20px rgba(0,0,0,0.05); padding: 40px; border: 1px solid var(--border-color); }
        .card-title { font-size: 22px; color: var(--primary-color); margin-bottom: 30px; padding-bottom: 10px; border-bottom: 2px solid #f1f3f5; font-weight: 600; }

        .form-group { margin-bottom: 25px; }
        .form-group label { display: block; margin-bottom: 8px; font-weight: 500; color: #495057; font-size: 14px; }
        .form-control { width: 100%; padding: 12px 16px; border: 1px solid var(--border-color); border-radius: 6px; font-size: 15px; transition: border-color 0.2s; background-color: #fdfdfd; }
        .form-control:focus { outline: none; border-color: var(--accent-color); background-color: #fff; box-shadow: 0 0 0 3px rgba(52,152,219,0.1); }
        .form-control[readonly] { background-color: #e9ecef; color: #6c757d; cursor: not-allowed; }

        .btn-submit { display: inline-block; background-color: #2ecc71; color: white; border: none; padding: 12px 30px; font-size: 16px; font-weight: 500; border-radius: 6px; cursor: pointer; transition: background 0.2s; }
        .btn-submit:hover { background-color: #27ae60; }

        /* 提示消息样式 */
        .alert { padding: 12px 20px; border-radius: 6px; margin-bottom: 20px; font-size: 14px; }
        .alert-success { background-color: #d4edda; color: #155724; border: 1px solid #c3e6cb; }
        .alert-danger { background-color: #f8d7da; color: #721c24; border: 1px solid #f5c6cb; }
    </style>
</head>
<body>

<div class="sidebar">
    <div class="sidebar-header">
        <h2>书店个人中心</h2>
    </div>
    <ul class="sidebar-menu">
        <li><a href="#" class="active">账号安全设置</a></li>
    </ul>
</div>

<div class="main-content">
    <div class="top-bar">
        <div class="page-title">修改个人资料</div>
        <div class="user-info">
            <span>当前登录：<strong><%= loginUser %></strong> (读者客户)</span>
            <a href="index.jsp" class="btn-home">返回商城首页</a>
        </div>
    </div>

    <div class="container">
        <div class="card">
            <div class="card-title">修改用户名与密码</div>

            <%-- 显示操作结果反馈 --%>
            <% String msg = (String) request.getAttribute("message"); %>
            <% String err = (String) request.getAttribute("error"); %>
            <% if(msg != null) { %> <div class="alert alert-success"><%= msg %></div> <% } %>
            <% if(err != null) { %> <div class="alert alert-danger"><%= err %></div> <% } %>

            <form action="UpdateProfileServlet" method="post">
                <input type="hidden" name="oldUsername" value="<%= loginUser %>">

                <div class="form-group">
                    <label>新用户名</label>
                    <input type="text" name="newUsername" class="form-control" value="<%= loginUser %>" required>
                </div>

                <div class="form-group">
                    <label>新密码 (留空表示不修改密码)</label>
                    <input type="password" name="newPassword" class="form-control" placeholder="请输入新密码">
                </div>

                <div class="form-group">
                    <label>确认新密码</label>
                    <input type="password" name="confirmPassword" class="form-control" placeholder="请再次输入新密码">
                </div>

                <button type="submit" class="btn-submit">保存修改</button>
            </form>
        </div>
    </div>
</div>

</body>
</html>
