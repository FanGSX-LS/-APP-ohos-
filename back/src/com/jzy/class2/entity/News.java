package com.jzy.class2.entity;

// 新闻实体类（对应news表）
public class News {
    private Integer newsId;     // 新闻ID（主键，对应news_id）
    private String username;    // 发布用户（关联admin_user表）
    private String title;       // 新闻标题
    private String content;     // 新闻内容
    private String image;       // 新闻图片（可选）
    private String createTime;  // 发布时间（datetime）

    // 无参构造
    public News() {}

    // 全参构造（newsId自增，createTime自动生成）
    public News(Integer newsId, String username, String title, String content,
                String image, String createTime) {
        this.newsId = newsId;
        this.username = username;
        this.title = title;
        this.content = content;
        this.image = image;
        this.createTime = createTime;
    }

    // Getter & Setter
    public Integer getNewsId() { return newsId; }
    public void setNewsId(Integer newsId) { this.newsId = newsId; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getImage() { return image; }
    public void setImage(String image) { this.image = image; }
    public String getCreateTime() { return createTime; }
    public void setCreateTime(String createTime) { this.createTime = createTime; }

    @Override
    public String toString() {
        return "News{" +
                "newsId=" + newsId +
                ", username='" + username + '\'' +
                ", title='" + title + '\'' +
                ", content='" + content + '\'' +
                ", image='" + image + '\'' +
                ", createTime='" + createTime + '\'' +
                '}';
    }
}