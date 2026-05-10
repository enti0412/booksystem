package com.example.booksystem;
public class Book {
    private int id;
    private String bookName;
    private String author;
    private double price;
    private int stock;
    private String imagePath;
    // 无参构造（JavaBean必须有）
    public Book() {}
    // 全参构造（方便创建对象）
    public Book(int id, String bookName, String author, double price, int stock, String imagePath) {
        this.id = id;
        this.bookName = bookName;
        this.author = author;
        this.price = price;
        this.stock = stock;
        this.imagePath = imagePath;
    }
    // --- Getter 和 Setter (必须写，IDEA可以用 Alt+Insert 自动生成) ---
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getBookName() { return bookName; }
    public void setBookName(String bookName) { this.bookName = bookName; }
    public String getAuthor() { return author; }
    public void setAuthor(String author) { this.author = author; }
    public double getPrice() { return price; }
    public void setPrice(double price) { this.price = price; }
    public int getStock() { return stock; }
    public void setStock(int stock) { this.stock = stock; }
    public String getImagePath() { return imagePath; }
    public void setImagePath(String imagePath) { this.imagePath = imagePath; }
}
