package com.example.booksystem;

import jakarta.servlet.ServletContext;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import java.util.List;

/**
 * 应用上下文生命周期监听器
 * 在应用启动时自动从数据库加载全部图书数据并缓存到 ServletContext 中，
 * 供 JSP 页面通过 EL 表达式作为备用的第二数据源直接访问。
 * 当管理员执行增/删/改操作后，由对应的 Servlet 主动调用 refreshBooks() 刷新缓存。
 */
@WebListener
public class BookServletContextListenner implements ServletContextListener {

    private static final String CACHED_BOOKS_KEY = "cachedBooks";

    /**
     * 应用启动时自动触发：从数据库读取全部图书，存入应用作用域
     */
    @Override
    public void contextInitialized(ServletContextEvent sce) {
        ServletContext context = sce.getServletContext();
        BookDAO bookDAO = new BookDAO();
        List<Book> bookList = bookDAO.getAllBooks();
        context.setAttribute(CACHED_BOOKS_KEY, bookList);
        System.out.println("[图书缓存监听器] 应用启动完成，已加载 " + bookList.size() + " 本图书至 ServletContext 全局缓存。");
    }

    /**
     * 应用关闭时触发：清理全局缓存引用
     */
    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        ServletContext context = sce.getServletContext();
        context.removeAttribute(CACHED_BOOKS_KEY);
        System.out.println("[图书缓存监听器] 应用已关闭，已移除全局图书缓存。");
    }

    /**
     * 供管理员操作后调用的静态刷新方法
     * 由 AddBookServlet / UpdateBookServlet / DeleteBookServlet 在数据库写操作成功后调用
     */
    public static void refreshBooks(ServletContext context) {
        BookDAO bookDAO = new BookDAO();
        List<Book> freshList = bookDAO.getAllBooks();
        context.setAttribute(CACHED_BOOKS_KEY, freshList);
        System.out.println("[图书缓存监听器] 管理员操作触发缓存刷新，当前缓存图书数量：" + freshList.size());
    }
}
