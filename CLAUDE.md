# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 项目概述

博库网上书店 (Boku Bookstore) -- Jakarta EE 在线图书商城系统。采用经典 Servlet + JSP 架构，无第三方框架。

## 构建与运行

```bash
# 编译打包
mvn clean package

# 运行测试（目前无测试用例）
mvn test

# 部署：将 target/booksystem-1.0-SNAPSHOT.war 部署到 Tomcat 10+
# 要求：Jakarta EE 6.0+ 兼容容器（Tomcat 10/11）
```

- **Java 版本**: 17
- **Servlet 容器**: Tomcat 10 或 11（Jakarta EE 6.0+）
- **数据库**: MySQL，连接远程 `124.71.33.192:3306/entibookstore`

## 技术栈

| 层 | 技术 |
|---|---|
| Web | Jakarta Servlet 6.1, JSP + JSTL 3.0 (jakarta.tags.core/fmt/functions) |
| 数据访问 | 原生 JDBC，每个 DAO 自行管理连接 |
| 安全 | 自定义 MD5 密码哈希 (`SecurityUtil.md5`)，Cookie 数字签名自动登录 |
| 构建 | Maven WAR 插件 |

## 架构分层

```
请求 → Filter 链 → Servlet → DAO → MySQL
                         ↓
                       JSP 视图
```

### 过滤器链（按 `filterName` 前缀序号执行）

1. **`01_CharacterEncodingFilter`** (`/*`) --全局 UTF-8 编码；对静态资源（images/ebooks/css/js）跳过 `text/html` Content-Type
2. **`02_LoginFilter`** (`/*`) --从 Cookie（`auto_user` + `auto_sign`）恢复登录态；防篡改校验：重算 `MD5(username + COOKIE_SALT)` 与客户端签名比对；Session 过期或用户名变更时自动从 DB 补全 Session
3. **`03_AdminAuthFilter`** (`/admin.jsp`, `/AddBookServlet`, `/DeleteBookServlet`, `/UpdateBookServlet`) --检查 `session.userRole == "admin"`，拦截非管理员

### Servlet 一览

| Servlet | URL 映射 | 功能 |
|---|---|---|
| `HomeServlet` | `/HomeServlet` | 官网首页，查 `book` 表前 4 本展示（注意：使用 `book` 表而非 `books`） |
| `BookListServlet` | `/index` | 书城大厅，支持 `?query=` 关键字搜索书名/作者 |
| `LoginServlet` | `/LoginServlet` | 登录：MD5 密码校验，设置 Session + Cookie 对（auto_user, auto_sign） |
| `RegisterServlet` | `/RegisterServlet` | 注册：检查用户名重复，默认角色 customer |
| `UpdateProfileServlet` | `/UpdateProfileServlet` | 修改用户名/密码：同步更新 Cookie、Session、购物车中的用户名 |
| `AddToCartServlet` | `/AddToCartServlet` | 加入购物车（DB 持久化） |
| `DeleteCartItemServlet` | `/DeleteCartItemServlet` | 从购物车删除单项（DB 持久化） |
| `RemoveFromCartServlet` | `/RemoveFromCartServlet` | 从购物车移除（Session 内 Map，与 DB 购物车是两套独立逻辑） |
| `AddBookServlet` | `/AddBookServlet` | 管理员添加图书 |
| `EditBookServlet` | `/EditBookServlet` | 管理员编辑图书回显 |
| `UpdateBookServlet` | `/UpdateBookServlet` | 管理员更新图书 |
| `DeleteBookServlet` | `/DeleteBookServlet` | 管理员删除图书 |
| `UpdateUserServlet` | `/UpdateUserServlet` | 管理员编辑用户 |
| `DeleteUserServlet` | `/DeleteUserServlet` | 管理员删除用户 |
| `DownloadServlet` | `/DownloadServlet` | 文件下载，强制 `Content-Disposition: attachment` |

### 数据模型

- **`Book`**: id, bookName, author, price, stock, imagePath, ebookPath(可为NULL)
- **`User`**: id, username, password(MD5密文), role(customer/admin)
- **`CartDAO`**: DB 表 `cart` (username, book_id, quantity)，购物车复用 `Book` 类（`stock` 字段被借用来存储购买数量）

### DAO 类

`BookDAO`, `UserDAO`, `CartDAO` -- 每个 DAO 硬编码相同的数据库连接信息（url/user/pwd），通过 `getConnection()` 获取连接。**注意：三个 DAO 中的数据库凭据需要保持一致。**

### JSP 公共组件

- `common/header.jsp` -- 顶部导航栏，包含在线人数（EL `${applicationScope.activeUsers}`）和用户状态（JSTL `<c:choose>`）
- `common/notice.jsp` -- 系统公告栏，接受 `username` 参数
- `common/footer.jsp` -- 页脚，动态年份 + 图书数量统计（`${fn:length(books)}`）

## 安全机制要点

1. **密码存储**: 注册和修改密码时通过 `SecurityUtil.md5()` 转为 32 位小写十六进制密文
2. **防二次加密**: `UserDAO.updateUser()` 用正则 `^[a-fA-F0-9]{32}$` 检测传入值是否已是 MD5 密文，若是则跳过加密
3. **自动登录**: 登录时下发 Cookie 对 `auto_user`(URL编码的用户名) + `auto_sign`(MD5(username + COOKIE_SALT))，`LoginFilter` 每次请求验证签名
4. **防篡改**: `SecurityUtil.COOKIE_SALT` 是服务端密钥，客户端无法伪造有效签名
5. **权限控制**: `AdminAuthFilter` 检查 `session.userRole == "admin"`；`admin.jsp` 内部也有二次校验

## 已知注意点

- `HomeServlet` 查询的表是 `book`（单数），而 `BookDAO` 操作的是 `books`（复数）-- 可能是历史遗留不一致
- 购物车存在两套实现并存：Session 内 Map（`RemoveFromCartServlet`）和 DB 持久化（`CartDAO` / `DeleteCartItemServlet`）
- 部分早期 Servlet（`HomeServlet`, `LoginServlet`, `UpdateProfileServlet`）直接内联 JDBC，未复用 DAO
- 数据库凭据散落在多处（三个 DAO + 两个 Servlet），修改时需全部同步
- `OnlineUserListener` 使用 `ConcurrentHashMap` 按 Session ID 去重统计在线人数，存储在 `ServletContext` 的 `activeUsers` 属性中
