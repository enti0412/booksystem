<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>Boku 书店 - 官方网站</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Helvetica Neue', Helvetica, 'PingFang SC', 'Microsoft YaHei', sans-serif;
        }
        body {
            background-color: #f8f9fa;
            color: #333;
            line-height: 1.6;
        }
        /* 高级通栏导航 */
        .navbar {
            background-color: #2c3e50;
            color: white;
            padding: 15px 40px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            position: sticky;
            top: 0;
            z-index: 1000;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }
        .brand {
            font-size: 24px;
            font-weight: bold;
            letter-spacing: 1px;
            color: #fff;
            text-decoration: none;
        }
        .brand span {
            color: #f1c40f;
        }
        .nav-links {
            display: flex;
            align-items: center;
            gap: 20px;
        }
        .nav-links a {
            color: #ecf0f1;
            text-decoration: none;
            font-size: 15px;
            transition: color 0.3s;
        }
        .nav-links a:hover {
            color: #f1c40f;
        }
        .btn-login {
            border: 1px solid #f1c40f;
            color: #f1c40f !important;
            padding: 6px 16px;
            border-radius: 20px;
            transition: all 0.3s !important;
        }
        .btn-login:hover {
            background-color: #f1c40f;
            color: #2c3e50 !important;
        }

        /* 巨幕品牌横幅 (Hero Section) */
        .hero {
            background: linear-gradient(135deg, #2c3e50 0%, #34495e 100%);
            color: white;
            padding: 100px 40px;
            text-align: center;
            position: relative;
            overflow: hidden;
        }
        .hero-content {
            position: relative;
            z-index: 2;
            max-width: 800px;
            margin: 0 auto;
        }
        .hero h1 {
            font-size: 48px;
            margin-bottom: 20px;
            font-weight: 700;
            letter-spacing: 2px;
        }
        .hero p {
            font-size: 18px;
            color: #bdc3c7;
            margin-bottom: 40px;
        }
        .btn-primary {
            background-color: #f1c40f;
            color: #2c3e50;
            padding: 14px 35px;
            border-radius: 30px;
            text-decoration: none;
            font-weight: bold;
            font-size: 16px;
            box-shadow: 0 6px 20px rgba(241, 196, 15, 0.4);
            transition: all 0.3s ease;
            display: inline-block;
        }
        .btn-primary:hover {
            transform: translateY(-3px);
            box-shadow: 0 8px 25px rgba(241, 196, 15, 0.6);
        }

        /* 特色服务板块 */
        .features {
            max-width: 1200px;
            margin: -40px auto 60px;
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 25px;
            padding: 0 20px;
            position: relative;
            z-index: 10;
        }
        .feature-card {
            background: white;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.05);
            text-align: center;
            transition: transform 0.3s;
        }
        .feature-card:hover {
            transform: translateY(-5px);
        }
        .feature-icon {
            font-size: 40px;
            margin-bottom: 15px;
        }
        .feature-card h3 {
            margin-bottom: 10px;
            color: #2c3e50;
        }
        .feature-card p {
            color: #7f8c8d;
            font-size: 14px;
        }

        /* 精选图书橱窗大厅 */
        .container {
            max-width: 1200px;
            margin: 0 auto 80px;
            padding: 0 20px;
        }
        .section-title {
            text-align: center;
            margin-bottom: 40px;
            position: relative;
            font-size: 28px;
            color: #2c3e50;
        }
        .section-title::after {
            content: '';
            display: block;
            width: 50px;
            height: 3px;
            background-color: #f1c40f;
            margin: 10px auto 0;
        }
        .book-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 30px;
        }
        .book-card {
            background: white;
            border-radius: 10px;
            overflow: hidden;
            box-shadow: 0 4px 15px rgba(0,0,0,0.05);
            transition: all 0.3s;
            display: flex;
            flex-direction: column;
        }
        .book-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 12px 25px rgba(0,0,0,0.1);
        }
        .book-cover-wrapper {
            background-color: #f5f6fa;
            padding: 20px;
            height: 240px;
            display: flex;
            justify-content: center;
            align-items: center;
        }
        .book-cover {
            max-height: 100%;
            max-width: 100%;
            object-fit: contain;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
        .book-info {
            padding: 20px;
            flex-grow: 1;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }
        .book-name {
            font-size: 16px;
            font-weight: bold;
            color: #2c3e50;
            margin-bottom: 5px;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        .book-author {
            font-size: 13px;
            color: #7f8c8d;
            margin-bottom: 15px;
        }
        .book-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .book-price {
            color: #e74c3c;
            font-weight: bold;
            font-size: 18px;
        }
        .btn-buy {
            background-color: #2c3e50;
            color: white;
            padding: 6px 14px;
            border-radius: 4px;
            text-decoration: none;
            font-size: 13px;
            transition: background 0.3s;
        }
        .btn-buy:hover {
            background-color: #f1c40f;
            color: #2c3e50;
        }

        /* 统一页脚 */
        footer {
            background-color: #2c3e50;
            color: #bdc3c7;
            text-align: center;
            padding: 30px;
            font-size: 14px;
            border-top: 3px solid #f1c40f;
        }
    </style>
</head>
<body>

<nav class="navbar">
    <a href="HomeServlet" class="brand">BOKU <span>书店官网</span></a>
    <div class="nav-links">
        <a href="index">进入书城</a>
        <a href="explore.html" target="_blank">幸运盲盒</a>
        <%
            // 从请求或Session中获取登录状态
            String loginUser = (String) session.getAttribute("loginUser");
            if (loginUser != null) {
        %>
        <span style="color: #bdc3c7; font-size: 14px;">
                    欢迎您，<strong style="color: #f1c40f;"><%= loginUser %></strong>
                </span>
        <a href="index" style="background-color: #f1c40f; color: #2c3e50; padding: 5px 15px; border-radius: 15px; font-weight: bold;">我的书城</a>

        <% } else { %>
        <span style="color: #95a5a6; font-size: 13px;">[游客模式]</span>
        <a href="login.jsp" class="btn-login">立即登录</a>
        <% } %>
    </div>
</nav>

<section class="hero">
    <div class="hero-content">
        <h1>遇见一本好书，开启一段全新旅程</h1>
        <p>欢迎来到 Boku 线上书苑。这里不仅有最新、最热的文学著作与专业教程，更有精选的互动盲盒与快捷的购物体验。在这里，让阅读成为一种生活方式。</p>
        <% if (loginUser != null) { %>
        <a href="index" class="btn-primary">您已登录，直接进入书城大厅 →</a>
        <% } else { %>
        <a href="index" class="btn-primary">即刻探索书城 (支持游客预览) →</a>
        <% } %>
    </div>
</section>

<section class="features">
    <div class="feature-card">
        <div class="feature-icon">📚</div>
        <h3>品类繁多</h3>
        <p>涵盖计算机、经管、经典文学等数万种优质正版图书。</p>
    </div>
    <div class="feature-card">
        <div class="feature-icon">⚡</div>
        <h3>极速配送</h3>
        <p>全仓闪电发货，高效物流体系让好书无需漫长等待。</p>
    </div>
    <div class="feature-card">
        <div class="feature-icon">🎁</div>
        <h3>神秘盲盒</h3>
        <p>特设趣味图书盲盒板块，抽取属于你的专属文学小幸运。</p>
    </div>
</section>

<main class="container">
    <h2 class="section-title">镇店之宝 · 热门精选</h2>

    <%-- 展示 ServletContext 缓存数据，验证 BookServletContextListenner 已生效 --%>
    <%
        java.util.List<com.example.booksystem.Book> cachedBooks =
            (java.util.List<com.example.booksystem.Book>) application.getAttribute("cachedBooks");
        int cachedCount = (cachedBooks != null) ? cachedBooks.size() : 0;
    %>
    <div style="text-align: center; margin-bottom: 25px; padding: 6px 20px; background: #ebf5fb; border-radius: 20px; display: inline-block; font-size: 13px; color: #2c3e50;">
        应用缓存(applicationScope.cachedBooks): <strong style="color: #2980b9;"><%= cachedCount %></strong> 本图书已就绪
    </div>

    <div class="book-grid">
        <%
            List<Map<String, Object>> featuredBooks = (List<Map<String, Object>>) request.getAttribute("featuredBooks");
            if (featuredBooks != null && !featuredBooks.isEmpty()) {
                for (Map<String, Object> book : featuredBooks) {
                    String cover = (String) book.get("cover");
                    if (cover == null || cover.trim().isEmpty()) {
                        cover = "images/default_book.jpg"; // 防御性缺省图
                    }
        %>
        <div class="book-card">
            <div class="book-cover-wrapper">
                <img src="<%= cover %>" class="book-cover" alt="图书封面">
            </div>
            <div class="book-info">
                <div>
                    <div class="book-name"><%= book.get("name") %></div>
                    <div class="book-author">作者：<%= book.get("author") %></div>
                </div>
                <div class="book-footer">
                    <div class="book-price">￥<%= book.get("price") %></div>
                    <a href="index" class="btn-buy">立即查看</a>
                </div>
            </div>
        </div>
        <%
            }
        } else {
        %>
        <div style="grid-column: span 4; text-align: center; color: #95a5a6; padding: 40px 0;">
            暂无精选图书上架，点击上方“进入书城”查看完整列表。
        </div>
        <% } %>
    </div>
</main>

<footer>
    <p>© 2026 Boku Online Bookstore. All Rights Reserved. 完美视觉美化版官网</p>
</footer>

</body>
</html>