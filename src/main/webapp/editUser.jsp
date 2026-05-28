<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.example.booksystem.User, com.example.booksystem.UserDAO" %>
<%
    // 1. 🌟 验证管理员权限（同时允许 root 用户和具有 admin 角色权限的用户进入）
    String loginUser = (String) request.getAttribute("loginUser");
    String userRole = (String) session.getAttribute("userRole");

    // 如果既不是 root 用户，session 里也没有 admin 角色，才拦截重定向
    if (!"root".equals(loginUser) && !"admin".equals(userRole)) {
        response.sendRedirect("index");
        return;
    }

    // 2. 获取传递过来的用户 ID 并查询用户信息进行回显
    String idStr = request.getParameter("id");
    User u = null;
    UserDAO userDAO = new UserDAO();
    if (idStr != null && !idStr.isEmpty()) {
        int id = Integer.parseInt(idStr);
        u = userDAO.getUserById(id);
    }

    if (u == null) {
        System.out.print("<script>alert('该用户不存在！'); window.location.href='admin.jsp';</script>");
        return;
    }
%>
<html>
<head>
    <title>修改用户信息 - 博库书店</title>
    <style>
        body { font-family: Arial, sans-serif; display: flex; justify-content: center; align-items: center; height: 100vh; background-color: #f1f5f9; margin: 0; }
        .edit-container { background: white; padding: 35px; border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.1); width: 360px; }
        h2 { text-align: center; color: #1e293b; margin-top: 0; margin-bottom: 20px; border-bottom: 2px solid #e2e8f0; padding-bottom: 10px; }
        .input-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 6px; color: #475569; font-weight: bold; font-size: 14px; }
        input[type="text"], input[type="password"], select { width: 100%; padding: 10px; border: 1px solid #cbd5e1; border-radius: 4px; box-sizing: border-box; font-size: 14px; background-color: #fff; }
        input[readonly] { background-color: #f8fafc; color: #64748b; cursor: not-allowed; }
        .btn-group { display: flex; gap: 10px; margin-top: 25px; }
        button { flex: 1; padding: 10px; border: none; border-radius: 4px; cursor: pointer; font-size: 15px; font-weight: bold; }
        .btn-save { background-color: #3b82f6; color: white; }
        .btn-save:hover { background-color: #2563eb; }
        .btn-cancel { background-color: #94a3b8; color: white; text-align: center; text-decoration: none; display: inline-block; line-height: 20px; }
        .btn-cancel:hover { background-color: #64748b; }
    </style>
</head>
<body>
<div class="edit-container">
    <h2>👥 编辑 user 资料</h2>
    <form action="UpdateUserServlet" method="post">
        <input type="hidden" name="id" value="<%= u.getId() %>">

        <div class="input-group">
            <label>用户名（不可修改）：</label>
            <input type="text" value="<%= u.getUsername() %>" readonly>
        </div>

        <div class="input-group">
            <label>密 码：</label>
            <input type="text" name="password" value="<%= u.getPassword() %>" required placeholder="请输入新密码">
        </div>

        <div class="input-group">
            <label>系统权限角色：</label>
            <select name="role">
                <option value="customer" <%= "customer".equals(u.getRole()) ? "selected" : "" %>>普通顾客 (customer)</option>
                <option value="admin" <%= "admin".equals(u.getRole()) ? "selected" : "" %>>系统管理员 (admin)</option>
            </select>
        </div>

        <div class="btn-group">
            <button type="submit" class="btn-save">保存修改</button>
            <a href="admin.jsp" class="btn-cancel" style="padding-top: 10px; box-sizing: border-box;">取消</a>
        </div>
    </form>
</div>
</body>
</html>