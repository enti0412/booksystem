<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>添加新书 - 博库书店</title>
    <style>
        .form-container { width: 400px; margin: 50px auto; padding: 20px; border: 1px solid #ddd; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .form-group { margin-bottom: 15px; }
        .form-group label { display: block; margin-bottom: 5px; font-weight: bold; }
        .form-group input { width: 100%; padding: 8px; box-sizing: border-box; border: 1px solid #ccc; border-radius: 4px; }
        .btn-submit { background: #007bff; color: white; border: none; padding: 10px 20px; width: 100%; border-radius: 4px; cursor: pointer; }
        .btn-submit:hover { background: #0056b3; }
    </style>
</head>
<body>
<div class="form-container">
    <h3>添加新图书</h3>
    <hr>
    <%-- 注意这个 enctype，上传文件必加 --%>
    <form action="AddBookServlet" method="post" enctype="multipart/form-data">
        <div class="form-group">
            <label>书名</label>
            <input type="text" name="bookName" required>
        </div>
        <div class="form-group">
            <label>作者</label>
            <input type="text" name="author" required>
        </div>
        <div class="form-group">
            <label>价格 (¥)</label>
            <input type="number" step="0.01" name="price" required>
        </div>
        <div class="form-group">
            <label>库存</label>
            <input type="number" name="stock" required>
        </div>
        <div class="form-group">
            <label>上传封面图片</label>
            <input type="file" name="coverImage" accept="image/*" required>
        </div>
        <button type="submit" class="btn-submit">保存并上架</button>
    </form>
    <p style="text-align: center;"><a href="index" style="color: #666; font-size: 12px;">返回首页</a></p>
</div>
</body>
</html>
