<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <title>添加图书 - 博库书店管理后台</title>
    <style>
        body {
            font-family: 'Helvetica Neue', Helvetica, Arial, sans-serif;
            background-color: #f4f7f6;
            margin: 0;
            padding: 0;
            color: #333;
        }
        .container {
            max-width: 600px;
            margin: 50px auto;
            background: #ffffff;
            padding: 40px;
            border-radius: 8px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.08);
        }
        h2 {
            text-align: center;
            color: #2c3e50;
            margin-bottom: 30px;
            font-weight: 600;
        }
        .form-group {
            margin-bottom: 20px;
        }
        .form-group label {
            display: block;
            font-weight: bold;
            margin-bottom: 8px;
            color: #34495e;
        }
        .form-group input[type="text"],
        .form-group input[type="number"],
        .form-group input[type="file"] {
            width: 100%;
            padding: 10px;
            border: 1px solid #ccc;
            border-radius: 4px;
            box-sizing: border-box;
            font-size: 14px;
        }
        .form-group input[type="file"] {
            background-color: #fcfcfc;
            padding: 6px 10px;
        }
        .file-hint {
            font-size: 12px;
            color: #7f8c8d;
            margin-top: 5px;
        }
        .btn-submit {
            width: 100%;
            background-color: #2c3e50;
            color: #ffffff;
            padding: 12px;
            border: none;
            border-radius: 4px;
            font-size: 16px;
            font-weight: bold;
            cursor: pointer;
            transition: background-color 0.2s;
            margin-top: 10px;
        }
        .btn-submit:hover {
            background-color: #34495e;
        }
        .back-link {
            display: block;
            text-align: center;
            margin-top: 20px;
            color: #7f8c8d;
            text-decoration: none;
            font-size: 14px;
        }
        .back-link:hover {
            color: #2c3e50;
        }
    </style>
</head>
<body>

<div class="container">
    <h2>添加新图书资源</h2>

    <form action="AddBookServlet" method="post" enctype="multipart/form-data">

        <div class="form-group">
            <label for="bookName">图书名称</label>
            <input type="text" id="bookName" name="bookName" placeholder="请输入图书完整名称" required>
        </div>

        <div class="form-group">
            <label for="author">作者</label>
            <input type="text" id="author" name="author" placeholder="请输入作者名字" required>
        </div>

        <div class="form-group">
            <label for="price">图书价格 (￥)</label>
            <input type="number" id="price" name="price" step="0.01" min="0" placeholder="0.00" required>
        </div>

        <div class="form-group">
            <label for="stock">入库库存</label>
            <input type="number" id="stock" name="stock" min="0" placeholder="0" required>
        </div>

        <div class="form-group">
            <label>封面图片</label>
            <input type="file" name="coverImage" accept="image/*" required>
            <div class="file-hint">请上传图书的前景封面，支持jpg和png常见图片格式。</div>
        </div>

        <div class="form-group">
            <label>电子书附件/资源 (可选)</label>
            <input type="file" name="ebookFile" accept=".pdf,.docx,.doc,.xlsx,.xls,.pptx,.epub,.txt">
            <div class="file-hint">可选填。支持上传：xls,txt,xlsx,docx,pdf,pptx,doc,epub等资源附件。</div>
        </div>

        <button type="submit" class="btn-submit">确认提交入库</button>
    </form>

    <a href="index" class="back-link">返回书城首页</a>
</div>

</body>
</html>
