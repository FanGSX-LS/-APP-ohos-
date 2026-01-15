package com.jzy.class2.entity;

// 评论实体类（对应comment表）
public class Comment {
    private Integer commentId;  // 评论ID（主键，对应comment_id）
    private String username;    // 评论用户（关联admin_user表）
    private Integer newsId;     // 关联新闻ID（关联news表）
    private String content;     // 评论内容
    private String createTime;  // 评论时间（datetime，自动生成）

    // 无参构造
    public Comment() {}

    // 全参构造（commentId自增，createTime自动生成）
    public Comment(Integer commentId, String username, Integer newsId,
                   String content, String createTime) {
        this.commentId = commentId;
        this.username = username;
        this.newsId = newsId;
        this.content = content;
        this.createTime = createTime;
    }

    // Getter & Setter
    public Integer getCommentId() { return commentId; }
    public void setCommentId(Integer commentId) { this.commentId = commentId; }
    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }
    public Integer getNewsId() { return newsId; }
    public void setNewsId(Integer newsId) { this.newsId = newsId; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getCreateTime() { return createTime; }
    public void setCreateTime(String createTime) { this.createTime = createTime; }

    @Override
    public String toString() {
        return "Comment{" +
                "commentId=" + commentId +
                ", username='" + username + '\'' +
                ", newsId=" + newsId +
                ", content='" + content + '\'' +
                ", createTime='" + createTime + '\'' +
                '}';
    }
}