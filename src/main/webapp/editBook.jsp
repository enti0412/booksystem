<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.example.booksystem.Book" %>
<%
    Book b = (Book)request.getAttribute("book");
%>
<html>
<head><title>修改图书</title></head>
<body>
<div style="width: 400px; margin: 50px auto; padding: 20px; border: 1px solid #ccc;">
    <h3>修改图书信息</h3>
    <form action="UpdateBookServlet" method="post">
        <%-- 隐藏域：要把 ID 传给后台，否则后台不知道改哪本书 --%>
        <input type="hidden" name="id" value="<%= b.getId() %>">

        <p>书名：<input type="text" name="bookName" value="<%= b.getBookName() %>"></p>
        <p>作者：<input type="text" name="author" value="<%= b.getAuthor() %>"></p>
        <p>价格：<input type="number" step="0.01" name="price" value="<%= b.getPrice() %>"></p>
        <p>库存：<input type="number" name="stock" value="<%= b.getStock() %>"></p>
        <button type="submit">提交修改</button>
    </form>
</div>
</body>
</html>