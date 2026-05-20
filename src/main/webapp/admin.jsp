<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, com.example.booksystem.Book, com.example.booksystem.User, com.example.booksystem.BookDAO, com.example.booksystem.UserDAO" %>
<%
    Object userObj = request.getAttribute("loginUser");
    String loginUser = (userObj != null) ? userObj.toString() : null;
    String userRole = (String) session.getAttribute("userRole");

    // 🌟 核心权限修改：只要用户名是 "root" 或者 session 角色是 "admin"，就允许留在这个页面
    if (!"root".equals(loginUser) && !"admin".equals(userRole)) {
        response.sendRedirect("index");
        return;
    }

    BookDAO bookDAO = new BookDAO();
    UserDAO userDAO = new UserDAO();
    List<Book> books = bookDAO.getAllBooks();
    List<User> users = userDAO.getAllUsers();
%>
<html>
<head>
    <title>博库书店 - 管理端后台</title>
    <style>
        body { font-family: Arial, sans-serif; display: flex; margin: 0; background: #f1f5f9; height: 100vh; }
        .sidebar { width: 240px; background: #1e293b; color: white; padding: 25px 0; }
        .sidebar h2 { padding: 0 25px; margin-bottom: 25px; font-size: 20px; color: #38bdf8; }
        .sidebar a { display: block; color: #cbd5e1; padding: 14px 25px; text-decoration: none; font-size: 15px; cursor: pointer; }
        .sidebar a:hover, .sidebar a.active { background: #334155; color: white; border-left: 4px solid #38bdf8; }
        .admin-main { flex: 1; padding: 35px; overflow-y: auto; }
        .card { background: white; padding: 25px; border-radius: 8px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); margin-bottom: 30px; display: none; }
        .card.active { display: block; } /* 仅显示活跃区域 */
        h3 { margin-top: 0; color: #0f172a; border-bottom: 2px solid #e2e8f0; padding-bottom: 10px; }
        table { width: 100%; border-collapse: collapse; margin-top: 12px; }
        th, td { padding: 12px; text-align: left; border-bottom: 1px solid #f1f5f9; }
        th { background: #f8fafc; color: #64748b; }
        .btn { padding: 6px 12px; border-radius: 4px; text-decoration: none; font-size: 13px; font-weight: bold; display: inline-block; }
        .btn-add { background: #10b981; color: white; margin-bottom: 15px; }
        .btn-edit { background: #3b82f6; color: white; margin-right: 5px; }
        .btn-del { background: #ef4444; color: white; }
    </style>
    <script>
        // 🌟 JavaScript 控制区域显隐切换
        function showSection(sectionId) {
            // 1. 隐藏所有卡片区域
            document.getElementById('users-section').classList.remove('active');
            document.getElementById('books-section').classList.remove('active');
            // 2. 取消侧边栏高亮
            document.getElementById('link-users').classList.remove('active');
            document.getElementById('link-books').classList.remove('active');

            // 3. 显示点击的指定区域，并高亮侧边栏超链接
            if (sectionId === 'users') {
                document.getElementById('users-section').classList.add('active');
                document.getElementById('link-users').classList.add('active');
            } else if (sectionId === 'books') {
                document.getElementById('books-section').classList.add('active');
                document.getElementById('link-books').classList.add('active');
            }
        }

        // 页面初始加载：默认显示“用户管理”
        window.onload = function() {
            showSection('users');
        };
    </script>
</head>
<body>
<div class="sidebar">
    <h2>博库书店系统后台</h2>
    <a id="link-users" onclick="showSection('users')">👥 用户管理</a>
    <a id="link-books" onclick="showSection('books')">📦 商品管理</a>
    <a href="index" style="color: #fbbf24; margin-top: 20px;">🏠 返回首页</a>
</div>

<div class="admin-main">
    <div class="card" id="users-section">
        <h3>👥 网上书店用户管理系统</h3>
        <table>
            <thead>
            <tr>
                <th>ID</th>
                <th>用户名</th>
                <th>密码</th>
                <th>系统角色</th>
                <th>操作</th>
            </tr>
            </thead>
            <tbody>
            <% for (User u : users) { %>
            <tr>
                <td><%= u.getId() %></td>
                <td><strong><%= u.getUsername() %></strong></td>
                <td><%= u.getPassword() %></td>
                <td><%= u.getRole() %></td>
                <td>
                    <a href="editUser.jsp?id=<%= u.getId() %>" class="btn btn-edit">编辑资料</a>
                    <% if (!"root".equals(u.getUsername())) { %>
                    <a href="DeleteUserServlet?id=<%= u.getId() %>" class="btn btn-del" onclick="return confirm('确认删除该用户吗？')">注销</a>
                    <% } %>
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>

    <div class="card" id="books-section">
        <h3>📦 网上书店商品管理系统</h3>
        <a href="addBook.jsp" class="btn btn-add">+ 添加新商品</a>
        <table>
            <thead>
            <tr>
                <th>封面</th>
                <th>书名</th>
                <th>作者</th>
                <th>价格</th>
                <th>库存</th>
                <th>操作</th>
            </tr>
            </thead>
            <tbody>
            <% for (Book b : books) { %>
            <tr>
                <td><img src="<%= b.getImagePath() %>" width="40" height="55" onerror="this.src='images/default_book.jpg'" style="object-fit: cover;" /></td>
                <td><strong><%= b.getBookName() %></strong></td>
                <td><%= b.getAuthor() %></td>
                <td style="color: #e11d48;">¥<%= b.getPrice() %></td>
                <td><%= b.getStock() %> 本</td>
                <td>
                    <a href="EditBookServlet?id=<%= b.getId() %>" class="btn btn-edit">编辑商品</a>
                    <a href="DeleteBookServlet?id=<%= b.getId() %>" class="btn btn-del" onclick="return confirm('确认下架《<%= b.getBookName() %>》吗？')">下架</a>
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>