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
        * { box-sizing: border-box; }
        .main-container { display: flex; margin: 30px auto; width: 92%; min-height: 500px; gap: 25px; }

        /* 🌟 美化侧边栏：采用圆角、深色系卡片和微投影，与官网风格高度统一 */
        .sidebar {
            width: 240px;
            background-color: #ffffff;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.05);
            border: 1px solid #eef2f5;
            align-self: flex-start;
        }
        .sidebar-title {
            font-size: 16px;
            font-weight: bold;
            color: #2c3e50;
            margin-bottom: 15px;
            padding-bottom: 8px;
            border-bottom: 2px solid #f1c40f;
        }
        .nav-item {
            display: block;
            padding: 10px 14px;
            margin-bottom: 10px;
            border-radius: 6px;
            text-decoration: none;
            font-weight: bold;
            font-size: 14px;
            transition: all 0.3s ease;
        }
        /* 官网、购物车、后台管理个性化微调 */
        .nav-home { background-color: #2c3e50; color: #ffffff !important; }
        .nav-home:hover { background-color: #34495e; transform: translateX(3px); }
        .nav-cart { background-color: #fdf6ec; color: #e67e22 !important; border: 1px solid #f9ecda; }
        .nav-cart:hover { background-color: #f9ecda; transform: translateX(3px); }
        .nav-admin { background-color: #fef0f0; color: #d35400 !important; border: 1px solid #fde2e2; }
        .nav-admin:hover { background-color: #fde2e2; transform: translateX(3px); }

        /* 🌟 新增：Customer专属后台入口视觉样式，与整体风格完美配套统一 */
        .nav-customer { background-color: #ebf5fb; color: #2980b9 !important; border: 1px solid #d4e6f1; }
        .nav-customer:hover { background-color: #d4e6f1; transform: translateX(3px); }

        .content { flex: 1; padding: 0; }
        .book-grid { display: flex; flex-wrap: wrap; gap: 25px; margin-top: 25px; }

        /* 🌟 美化商品卡片：与官网设计语言呼应，高级质感悬停 */
        .book-card {
            border: 1px solid #eef2f5;
            padding: 18px;
            width: 220px;
            text-align: center;
            transition: all 0.3s ease;
            border-radius: 10px;
            background: #fff;
            box-shadow: 0 4px 10px rgba(0,0,0,0.02);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }
        .book-card:hover {
            box-shadow: 0 10px 25px rgba(0,0,0,0.08);
            border-color: #2c3e50;
            transform: translateY(-6px);
        }
        .price { color: #e74c3c; font-weight: bold; font-size: 1.15em; margin: 8px 0; }
        .author { color: #7f8c8d; font-size: 0.9em; margin: 5px 0; }
        .stock { color: #95a5a6; font-size: 0.85em; margin: 5px 0; }

        /* 按钮统一使用高级深灰色，悬停变质感金 */
        .btn-buy {
            cursor: pointer;
            background: #2c3e50;
            color: white;
            border: none;
            padding: 9px 15px;
            border-radius: 5px;
            margin-top: 12px;
            width: 100%;
            font-size: 14px;
            font-weight: bold;
            transition: all 0.3s;
        }
        .btn-buy:hover { background: #f1c40f; color: #2c3e50; }

        /* 搜索栏样式升级 */
        .search-container { display: flex; align-items: center; gap: 8px; }
        .search-input { padding: 8px 14px; border: 1px solid #ddd; border-radius: 6px; font-size: 14px; width: 220px; transition: all 0.3s; }
        .search-input:focus { border-color: #2c3e50; outline: none; }
        .btn-search { background: #2c3e50; color: white; border: none; padding: 8px 16px; border-radius: 6px; cursor: pointer; font-size: 14px; font-weight: bold; transition: background 0.3s; }
        .btn-search:hover { background: #34495e; }

        /* 底部操作链接样式 */
        .action-links { margin-top: 14px; font-size: 12px; border-top: 1px solid #f1f1f1; padding-top: 12px; display: flex; justify-content: center; gap: 5px; }
        .action-links a { text-decoration: none; }
        .link-edit { color: #f39c12; }
        .link-edit:hover { text-decoration: underline; }
        .link-del { color: #e74c3c; }
        .link-del:hover { text-decoration: underline; }
        .link-down { color: #27ae60; }
        .link-down:hover { text-decoration: underline; }

        /* ✨ 新增：电子书双下载模式区域样式组件，确保与项目视觉美感一致 */
        .ebook-box {
            margin: 12px 0 4px 0;
            padding: 10px;
            background: #f8f9fa;
            border-radius: 8px;
            border: 1px dashed #dcdfe6;
            text-align: left;
        }
        .ebook-title {
            font-size: 12px;
            color: #34495e;
            font-weight: bold;
            margin-bottom: 8px;
            display: flex;
            align-items: center;
            gap: 3px;
        }
        .ebook-btn-group {
            display: flex;
            gap: 6px;
        }
        .btn-mode {
            flex: 1;
            text-align: center;
            font-size: 11px;
            padding: 6px 0;
            color: white;
            border-radius: 4px;
            text-decoration: none;
            font-weight: bold;
            transition: all 0.2s ease;
        }
        .btn-link-mode { background-color: #27ae60; }
        .btn-link-mode:hover { background-color: #219653; }
        .btn-prog-mode { background-color: #2980b9; }
        .btn-prog-mode:hover { background-color: #2471a3; }
    </style>
</head>
<body style="margin: 0; background-color: #f8f9fa;">
<%@ include file="common/header.jsp" %>
<div class="main-container">

    <aside class="sidebar">
        <div class="sidebar-title">快捷导航</div>

        <a href="HomeServlet" class="nav-item nav-home">🏛️ 返回书店官网</a>

        <a href="cart.jsp" class="nav-item nav-cart">🛒 我的购物车</a>

        <%-- 🌟 核心修改点：根据当前身份，动态渲染管理入口或个人中心入口，不破坏任何原本功能 --%>
        <% if (isAdmin) { %>
        <div class="sidebar-title" style="margin-top: 20px; border-bottom: 2px solid #e74c3c;">管理中心</div>
        <a href="admin.jsp" class="nav-item nav-admin">⚙️ 后台管理</a>
        <% } else if (loginUser != null) { %>
        <div class="sidebar-title" style="margin-top: 20px; border-bottom: 2px solid #3498db;">用户中心</div>
        <a href="customer_profile.jsp" class="nav-item nav-customer">👤 个人中心</a>
        <% } %>
    </aside>

    <main class="content">
        <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #eef2f5; padding-bottom: 15px;">
            <h2 style="margin: 0; color: #2c3e50; font-size: 24px;">今日热门推荐</h2>

            <%-- 商品搜索功能（保持你原有逻辑绝对不变） --%>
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

        <%-- 展示 ServletContext 缓存数据，验证 BookServletContextListenner 已生效 --%>
        <%
            java.util.List<com.example.booksystem.Book> cachedBooks =
                (java.util.List<com.example.booksystem.Book>) application.getAttribute("cachedBooks");
            int cachedCount = (cachedBooks != null) ? cachedBooks.size() : 0;
        %>
        <div style="margin: 10px 0; padding: 8px 16px; background: #ebf5fb; border-left: 4px solid #2980b9; border-radius: 4px; font-size: 13px; color: #2c3e50; display: flex; align-items: center; gap: 20px;">
            <span>应用缓存(applicationScope.cachedBooks): <strong style="color: #2980b9;"><%= cachedCount %></strong> 本</span>
            <span style="color: #bdc3c7;">|</span>
            <span>本次查询(request.books): <strong style="color: #27ae60;"><%= books.size() %></strong> 本</span>
        </div>

        <div class="book-grid">
            <% if (!books.isEmpty()) {
                for (Book b : books) { %>
            <div class="book-card">
                <div>
                    <img src="<%= b.getImagePath() %>" width="100%" height="220" alt="封面"
                         onerror="this.src='images/default_book.jpg'" style="object-fit: cover; border-radius: 6px; box-shadow: 0 4px 8px rgba(0,0,0,0.05);" />
                    <h4 style="margin: 12px 0 5px 0; height: 45px; overflow: hidden; color: #2c3e50; font-size: 15px; line-height: 1.4; text-align: left;"><%= b.getBookName() %></h4>
                    <p class="author" style="text-align: left;">作者：<%= b.getAuthor() %></p>
                </div>

                <div>
                    <p class="price" style="text-align: left;">¥<%= b.getPrice() %></p>
                    <p class="stock" style="text-align: left;">库存：<%= b.getStock() %> 本</p>

                    <%-- ✨ 新增功能：电子书资源下载双模块 (完美解决 xls, txt, xlsx, docx, pdf, pptx, doc, epub, jpg, png 等格式的联合需求) --%>
                    <% if (b.getEbookPath() != null && !b.getEbookPath().trim().isEmpty()) { %>
                    <div class="ebook-box">
                        <div class="ebook-title">📖 电子书附件下载：</div>
                        <div class="ebook-btn-group">
                            <a href="<%= b.getEbookPath() %>" download class="btn-mode btn-link-mode" title="直接触发浏览器内置的默认链接下载">
                                链接下载
                            </a>
                            <a href="DownloadServlet?filePath=<%= b.getEbookPath() %>" class="btn-mode btn-prog-mode" title="编程强制唤醒另存为对话框下载">
                                编程下载
                            </a>
                        </div>
                    </div>
                    <% } else { %>
                    <div style="margin: 10px 0; font-size: 12px; color: #bdc3c7; text-align: center; font-style: italic;">
                        ⏱️ 暂无关联电子书
                    </div>
                    <% } %>

                    <%-- 加入购物车表单 --%>
                    <form action="AddToCartServlet" method="post" style="margin:0;">
                        <input type="hidden" name="bookId" value="<%= b.getId() %>">
                        <button type="submit" class="btn-buy">加入购物车</button>
                    </form>

                    <%-- 🌟 管理员高级操作项 (原封不动保留，不破坏管理员权限体系) --%>
                    <% if (isAdmin) { %>
                    <div class="action-links">
                        <a href="EditBookServlet?id=<%= b.getId() %>" class="link-edit">编辑</a>
                        <span style="color: #ddd;">|</span>
                        <a href="DownloadServlet?filePath=<%= b.getImagePath() %>" class="link-down">下载</a>
                        <span style="color: #ddd;">|</span>
                        <a href="DeleteBookServlet?id=<%= b.getId() %>" class="link-del" onclick="return confirm('确定要删除《<%= b.getBookName() %>》吗？')">删除</a>
                    </div>
                    <% } %>
                </div>
            </div>
            <% }
            } else { %>
            <div style="padding: 60px; text-align: center; width: 100%; color: #95a5a6; background: #fff; border-radius: 8px; border: 1px dashed #cbd5e1;">
                <p style="font-size: 15px; margin: 0;">数据库里空空如也...</p>
            </div>
            <% } %>
        </div>
    </main>
</div>

<footer style="text-align: center; margin-top: 60px; padding: 30px 0; border-top: 1px solid #eef2f5; background-color: #ffffff; color: #7f8c8d;">
    <div style="margin-bottom: 12px;">
        <a href="about.html" style="color: #34495e; text-decoration: none; margin: 0 15px; font-size: 14px;">📖 关于我们</a> |
        <a href="contact.html" style="color: #34495e; text-decoration: none; margin: 0 15px; font-size: 14px;">📞 联系我们</a> |
        <a href="help.html" style="color: #34495e; text-decoration: none; margin: 0 15px; font-size: 14px;">❓ 使用帮助</a>
    </div>
</footer>

<%@ include file="common/footer.jsp" %>
</body>
</html>