<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, com.example.booksystem.Book, com.example.booksystem.CartDAO" %>
<%
    // 1. 安全获取 loginUser，未登录重定向
    String loginUser = (String) request.getAttribute("loginUser");
    if (loginUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    CartDAO cartDAO = new CartDAO();

    // 2. 结算逻辑：清空购物车并重定向回当前页
    if ("1".equals(request.getParameter("checkout"))) {
        cartDAO.clearCart(loginUser);
        response.sendRedirect("cart.jsp?success=1");
        return;
    }

    // 3. 获取用户当前的购物车商品列表
    List<Book> items = cartDAO.getCartItems(loginUser);
%>
<html>
<head>
    <title>我的购物车 - 博库书店</title>
    <style>
        body { font-family: Arial, sans-serif; background: #f4f6f8; margin: 0; padding: 20px; }
        .cart-container { max-width: 800px; margin: 30px auto; background: white; padding: 30px; border-radius: 8px; box-shadow: 0 4px 12px rgba(0,0,0,0.05); }
        h2 { border-bottom: 2px solid #edf2f7; padding-bottom: 12px; margin-top: 0; }
        table { width: 100%; border-collapse: collapse; margin-top: 15px; }
        th, td { padding: 12px; text-align: left; border-bottom: 1px solid #edf2f7; }
        th { background: #f7fafc; color: #4a5568; }
        .total-box { margin-top: 20px; text-align: right; font-size: 1.2em; font-weight: bold; color: #2d3748; }
        .btn-pay { padding: 10px 25px; background: #3182ce; color: white; border: none; border-radius: 4px; cursor: pointer; font-size: 16px; text-decoration: none; display: inline-block; }

        /* 🌟 新增：移除按钮样式 */
        .btn-remove { padding: 4px 10px; background: #e53e3e; color: white; border-radius: 3px; text-decoration: none; font-size: 12px; font-weight: bold; }
        .btn-remove:hover { background: #c53030; }
    </style>
</head>
<body>
<div class="cart-container">
    <h2>我的购物车 (用户：<%= loginUser %>)</h2>
    <% if ("1".equals(request.getParameter("success"))) { %>
    <p style="color: #27ae60; font-weight: bold; text-align: center; background: #e8f5e9; padding: 10px; border-radius: 4px;">结账成功，谢谢惠顾！</p>
    <% } %>

    <% if (!items.isEmpty()) {
        double grandTotal = 0;
    %>
    <table>
        <thead>
        <tr>
            <th>书名</th>
            <th>单价</th>
            <th>数量</th>
            <th>小计</th>
            <th>操作</th> <%-- 🌟 增加操作列 --%>
        </tr>
        </thead>
        <tbody>
        <% for (Book b : items) {
            double subTotal = b.getPrice() * b.getStock(); // 借用 stock 代表数量
            grandTotal += subTotal;
        %>
        <tr>
            <td><%= b.getBookName() %></td>
            <td>¥<%= b.getPrice() %></td>
            <td><%= b.getStock() %> 本</td>
            <td>¥<%= subTotal %></td>
            <td>
                <%-- 🌟 移除购物车商品请求，将用户和图书ID作为参数提交 --%>
                <a href="DeleteCartItemServlet?bookId=<%= b.getId() %>" class="btn-remove" onclick="return confirm('确认要从购物车中移除《<%= b.getBookName() %>》吗？')">移除</a>
            </td>
        </tr>
        <% } %>
        </tbody>
    </table>
    <div class="total-box">总计金额: <span style="color: #e53e3e;">¥<%= grandTotal %></span></div>
    <div style="text-align: right; margin-top: 15px;">
        <a href="cart.jsp?checkout=1" class="btn-pay">立即结算</a>
    </div>
    <% } else { %>
    <p style="padding: 30px; text-align: center; color: #718096;">您的购物车空空的，快去挑选商品吧！</p>
    <% } %>
    <p style="text-align: center; margin-top: 20px;"><a href="index" style="color: #4299e1; text-decoration: none;">⬅️ 返回书店首页</a></p>
</div>
</body>
</html>