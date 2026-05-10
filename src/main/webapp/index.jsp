<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.example.booksystem.Book" %>
<%
    // 1. 安全获取 loginUser
    Object userObj = request.getAttribute("loginUser");
    String loginUser = (userObj != null) ? userObj.toString() : null;

    // 2. 获取图书列表对象
    Object booksObj = request.getAttribute("books");

    // 3. 防错重定向
    if (booksObj == null) {
        response.sendRedirect("index");
        return;
    }

    // 4. 强转列表
    List<Book> books = (List<Book>) booksObj;

    // 5. 判断是否为管理员，用于控制前台按钮的显示
    String userRole = (String) session.getAttribute("userRole");
    boolean isAdmin = "root".equals(loginUser) || "admin".equals(userRole);
%>
<html>
<head>
    <title>博库网上书店 - 首页</title>
    <style>
        .main-container { display: flex; margin: 20px auto; width: 90%; min-height: 400px; }
        .sidebar { width: 200px; background-color: #f8f9fa; padding: 15px; border: 1px solid #ddd; }
        .content { flex: 1; padding: 0 20px; }
        .nav-link { color: #2980b9; text-decoration: none; }
        .nav-link:hover { text-decoration: underline; }
        .book-grid { display: flex; flex-wrap: wrap; gap: 20px; margin-top: 20px; }
        .book-card { border: 1px solid #eee; padding: 15px; width: 200px; text-align: center; transition: 0.3s; border-radius: 5px; background: #fff; }
        .book-card:hover { box-shadow: 0 4px 10px rgba(0,0,0,0.1); border-color: #007bff; transform: translateY(-5px); }
        .price { color: #e74c3c; font-weight: bold; font-size: 1.1em; margin: 5px 0; }
        .author { color: #666; font-size: 0.9em; margin: 5px 0; }
        .stock { color: #7f8c8d; font-size: 0.85em; margin: 5px 0; }
        .btn-buy { cursor:pointer; background:#007bff; color:white; border:none; padding:8px 15px; border-radius:3px; margin-top: 10px; width: 100%; font-size: 14px; }
        .btn-buy:hover { background:#0056b3; }

        /* 搜索栏样式 */
        .search-container { display: flex; align-items: center; gap: 8px; }
        .search-input { padding: 6px 12px; border: 1px solid #ccc; border-radius: 4px; font-size: 14px; width: 200px; }
        .btn-search { background: #34495e; color: white; border: none; padding: 6px 14px; border-radius: 4px; cursor: pointer; font-size: 14px; }
        .btn-search:hover { background: #2c3e50; }

        /* 底部操作链接样式 */
        .action-links { margin-top: 12px; font-size: 12px; border-top: 1px solid #f1f1f1; padding-top: 10px; }
        .action-links a { text-decoration: none; margin: 0 2px; }
        .link-edit { color: #f39c12; }
        .link-edit:hover { text-decoration: underline; }
        .link-del { color: #e74c3c; }
        .link-del:hover { text-decoration: underline; }
        .link-down { color: #27ae60; }
        .link-down:hover { text-decoration: underline; }
    </style>
</head>
<body style="margin: 0; background-color: #f4f7f6;">
<%@ include file="common/header.jsp" %>
<div class="main-container">
    <aside class="sidebar">


        <div style="margin-top: 25px; border-top: 1px solid #ddd; padding-top: 15px;">
            <a href="cart.jsp" class="nav-link" style="font-weight: bold; color: #e67e22;">🛒 我的购物车</a>
            <% if (isAdmin) { %>
            <br/><br/>
            <a href="admin.jsp" class="nav-link" style="font-weight: bold; color: #d35400;">⚙️ 后台管理</a>
            <% } %>
        </div>
    </aside>
    <main class="content">
        <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #eee; padding-bottom: 10px;">
            <h2 style="margin: 0;">今日热门推荐</h2>

            <%-- 商品搜索功能 --%>
            <form action="index" method="get" class="search-container" style="margin: 0;">
                <input type="text" name="query" class="search-input" placeholder="搜索书名或作者..." value="<%= request.getParameter("query") != null ? request.getParameter("query") : "" %>">
                <button type="submit" class="btn-search">搜索</button>
            </form>
        </div>
        <div style="margin-top: 15px;">
            <jsp:include page="common/notice.jsp">
                <jsp:param name="username" value='<%= (loginUser != null ? loginUser : "访客") %>' />
            </jsp:include>
        </div>
        <div class="book-grid">
            <% if (!books.isEmpty()) {
                for (Book b : books) { %>
            <div class="book-card">
                <img src="<%= b.getImagePath() %>" width="150" height="200" alt="封面"
                     onerror="this.src='images/default_book.jpg'" style="object-fit: cover; border-radius: 3px;" />
                <h4 style="margin: 10px 0 5px 0; height: 45px; overflow: hidden;"><%= b.getBookName() %></h4>
                <p class="author">作者：<%= b.getAuthor() %></p>
                <p class="price">¥<%= b.getPrice() %></p>
                <p class="stock">库存：<%= b.getStock() %> 本</p>

                <%-- 加入购物车表单 --%>
                <form action="AddToCartServlet" method="post" style="margin:0;">
                    <input type="hidden" name="bookId" value="<%= b.getId() %>">
                    <button type="submit" class="btn-buy">加入购物车</button>
                </form>

                <%-- 🌟 只有管理员登录，才会展示编辑、下载和删除 --%>
                <% if (isAdmin) { %>
                <div class="action-links">
                    <a href="EditBookServlet?id=<%= b.getId() %>" class="link-edit">编辑</a>
                    <span style="color: #ddd;">|</span>
                    <a href="DownloadServlet?filePath=<%= b.getImagePath() %>" class="link-down">下载封面</a>
                    <span style="color: #ddd;">|</span>
                    <a href="DeleteBookServlet?id=<%= b.getId() %>" class="link-del" onclick="return confirm('确定要删除《<%= b.getBookName() %>》吗？')">删除</a>
                </div>
                <% } %>
            </div>
            <% }
            } else { %>
            <div style="padding: 40px; text-align: center; width: 100%; color: #999;">
                <p>数据库里空空如也...</p>
            </div>
            <% } %>
        </div>
    </main>
</div>

<footer style="text-align: center; margin-top: 50px; padding: 25px 0; border-top: 1px solid #e2e8f0; color: #64748b;">
    <div style="margin-bottom: 10px;">
        <a href="about.html" style="color: #2980b9; text-decoration: none; margin: 0 12px; font-size: 14px;">📖 关于我们</a> |
        <a href="contact.html" style="color: #2980b9; text-decoration: none; margin: 0 12px; font-size: 14px;">📞 联系我们</a> |
        <a href="help.html" style="color: #2980b9; text-decoration: none; margin: 0 12px; font-size: 14px;">❓ 使用帮助</a>
    </div>
</footer>

<%@ include file="common/footer.jsp" %>
</body>
</html>