<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List, com.example.booksystem.Book, com.example.booksystem.CartDAO, com.example.booksystem.BookDAO" %>
<%
    // 1. 安全获取 loginUser，未登录重定向
    String loginUser = (String) request.getAttribute("loginUser");
    if (loginUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    CartDAO cartDAO = new CartDAO();
    BookDAO bookDAO = new BookDAO();
    String stockErrorMsg = null; // 用于存储库存不足时的精美弹窗提示

    // 2. 增强后的结算逻辑：先做全局库存检查，全部通过后再扣减库存并清空购物车
    if ("1".equals(request.getParameter("checkout"))) {
        List<Book> checkoutItems = cartDAO.getCartItems(loginUser);
        boolean isStockEnough = true;

        // 【第一阶段：前置整体校验】
        for (Book b : checkoutItems) {
            int currentStock = bookDAO.getStockById(b.getId());
            int countInCart = b.getStock(); // 借用 b.getStock() 代表购物车里的购买数量

            if (currentStock < countInCart) {
                isStockEnough = false;
                stockErrorMsg = "结算失败！商品【" + b.getBookName() + "】库存不足（当前系统库存: " + currentStock + " 本，您购买了: " + countInCart + " 本）。请调整数量。";
                break; // 只要有任意一本书库存不够，直接终止全部结算过程，防止部分扣减
            }
        }

        // 【第二阶段：根据校验结果处理】
        if (isStockEnough) {
            // 所有商品库存充足，开始循环执行实际扣减
            for (Book b : checkoutItems) {
                bookDAO.reduceStock(b.getId(), b.getStock());
            }
            // 清空当前用户的购物车记录
            cartDAO.clearCart(loginUser);
            // 重定向，携带成功标志
            response.sendRedirect("cart.jsp?success=1");
            return;
        }
    }

    // 3. 获取用户当前的购物车商品列表（若因为库存被拦截，items会完整保留并回显）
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

<%-- 🌟 新增：如果发生了库存不足错误，输出隐藏域供外部 JS 组件读取展示 --%>
<% if (stockErrorMsg != null) { %>
<input type="hidden" id="stockErrorInput" value="<%= stockErrorMsg %>">
<% } %>

<script>
    // 页面完全加载后执行系统的全局高亮提示组件
    window.addEventListener('DOMContentLoaded', function() {
        var errorInput = document.getElementById('stockErrorInput');
        if (errorInput && errorInput.value) {
            // 动态构建美观高级的通知弹窗
            var alertBox = document.createElement('div');
            alertBox.style.position = 'fixed';
            alertBox.style.top = '25px';
            alertBox.style.left = '50%';
            alertBox.style.transform = 'translateX(-50%)';
            alertBox.style.backgroundColor = '#e53e3e'; /* 精确呼应你系统自带的深红主题色 */
            alertBox.style.color = '#ffffff';
            alertBox.style.padding = '14px 28px';
            alertBox.style.borderRadius = '6px';
            alertBox.style.boxShadow = '0 10px 25px rgba(229, 62, 62, 0.3)';
            alertBox.style.zIndex = '9999';
            alertBox.style.fontSize = '15px';
            alertBox.style.fontWeight = 'bold';
            alertBox.style.transition = 'all 0.4s ease';
            alertBox.style.border = '1px solid #c53030';
            alertBox.innerHTML = '⚠️ ' + errorInput.value;

            document.body.appendChild(alertBox);

            // 4.5 秒后平滑移出并淡出销毁
            setTimeout(function() {
                alertBox.style.opacity = '0';
                alertBox.style.top = '10px';
                setTimeout(function() { alertBox.remove(); }, 400);
            }, 4500);
        }
    });
</script>
</body>
</html>