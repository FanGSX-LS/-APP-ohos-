package com.jzy.class2.service;

import com.jzy.class2.dao.CommentDao;
import com.jzy.class2.dao.NewsDao;
import com.jzy.class2.dao.SysUserDao;
import com.jzy.class2.entity.Comment;

import java.sql.SQLException;
import java.util.List;

// 评论Service层（包含所有业务逻辑+关联校验）
public class CommentService {
    private final CommentDao commentDao = new CommentDao();
    private final SysUserDao userDao = new SysUserDao(); // 校验评论用户存在
    private final NewsDao newsDao = new NewsDao();       // 校验关联新闻存在

    // 1. 查询所有评论
    public List<Comment> getAllComments() throws SQLException, ClassNotFoundException {
        return commentDao.getAllComments();
    }

    // 2. 根据评论ID查询
    public Comment getCommentById(Integer commentId) throws SQLException, ClassNotFoundException {
        if (commentId == null || commentId <= 0) return null;
        return commentDao.getCommentById(commentId);
    }

    // 3. 根据news_id查询该新闻的所有评论
    public List<Comment> getCommentsByNewsId(Integer newsId) throws SQLException, ClassNotFoundException {
        // 参数校验：newsId非空且大于0
        if (newsId == null || newsId <= 0) return List.of();
        // 校验新闻是否存在（避免查询不存在的新闻ID）
        if (newsDao.getNewsById(newsId) == null) return List.of();
        return commentDao.getCommentsByNewsId(newsId);
    }

    // 4. 新增评论（校验用户、新闻存在）
    public boolean addComment(Comment comment) throws SQLException, ClassNotFoundException {
        if (comment == null) return false;
        // 必传字段校验
        if (comment.getUsername() == null || comment.getUsername().trim().isEmpty()) return false;
        if (comment.getNewsId() == null || comment.getNewsId() <= 0) return false;
        if (comment.getContent() == null || comment.getContent().trim().isEmpty()) return false;
        // 关联校验：用户是否存在（admin_user表）
        if (userDao.getUserByUsername(comment.getUsername().trim()) == null) return false;
        // 关联校验：新闻是否存在（news表）
        if (newsDao.getNewsById(comment.getNewsId()) == null) return false;
        // 字段trim处理
        comment.setUsername(comment.getUsername().trim());
        comment.setContent(comment.getContent().trim());
        return commentDao.addComment(comment);
    }

    // 5. 更新评论（仅更新内容，校验评论存在）
    public boolean updateComment(Comment comment) throws SQLException, ClassNotFoundException {
        if (comment == null || comment.getCommentId() == null || comment.getCommentId() <= 0) return false;
        // 内容非空校验
        if (comment.getContent() == null || comment.getContent().trim().isEmpty()) return false;
        // 校验评论是否存在
        if (commentDao.getCommentById(comment.getCommentId()) == null) return false;
        // 字段trim处理
        comment.setContent(comment.getContent().trim());
        return commentDao.updateComment(comment);
    }

    // 6. 删除评论
    public boolean deleteComment(Integer commentId) throws SQLException, ClassNotFoundException {
        if (commentId == null || commentId <= 0) return false;
        if (commentDao.getCommentById(commentId) == null) return false;
        return commentDao.deleteComment(commentId);
    }
}