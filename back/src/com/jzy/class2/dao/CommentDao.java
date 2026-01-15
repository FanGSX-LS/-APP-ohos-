package com.jzy.class2.dao;

import com.jzy.class2.entity.Comment;
import com.jzy.class2.util.DbConnect;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

// 评论Dao层（操作comment表，包含所有增删改查+按news_id查询）
public class CommentDao {

    // 1. 查询所有评论
    public List<Comment> getAllComments() throws SQLException, ClassNotFoundException {
        List<Comment> list = new ArrayList<>();
        String sql = "SELECT comment_id, username, news_id, content, create_time FROM news_comment ORDER BY create_time DESC";
        ResultSet rs = null;
        try {
            rs = DbConnect.select(sql, null);
            while (rs.next()) {
                Comment comment = new Comment();
                comment.setCommentId(rs.getInt("comment_id"));
                comment.setUsername(rs.getString("username"));
                comment.setNewsId(rs.getInt("news_id"));
                comment.setContent(rs.getString("content"));
                comment.setCreateTime(rs.getString("create_time"));
                list.add(comment);
            }
        } finally {
            if (rs != null) rs.close();
        }
        return list;
    }

    // 2. 根据评论ID查询
    public Comment getCommentById(Integer commentId) throws SQLException, ClassNotFoundException {
        Comment comment = null;
        String sql = "SELECT comment_id, username, news_id, content, create_time FROM news_comment WHERE comment_id=?";
        Object[] params = new Object[]{commentId};
        ResultSet rs = null;
        try {
            rs = DbConnect.select(sql, params);
            if (rs.next()) {
                comment = new Comment();
                comment.setCommentId(rs.getInt("comment_id"));
                comment.setUsername(rs.getString("username"));
                comment.setNewsId(rs.getInt("news_id"));
                comment.setContent(rs.getString("content"));
                comment.setCreateTime(rs.getString("create_time"));
            }
        } finally {
            if (rs != null) rs.close();
        }
        return comment;
    }

    // 3. 根据news_id查询该新闻的所有评论（按时间降序）
    public List<Comment> getCommentsByNewsId(Integer newsId) throws SQLException, ClassNotFoundException {
        List<Comment> list = new ArrayList<>();
        String sql = "SELECT comment_id, username, news_id, content, create_time " +
                "FROM news_comment WHERE news_id=? ORDER BY create_time DESC";
        Object[] params = new Object[]{newsId};
        ResultSet rs = null;
        try {
            rs = DbConnect.select(sql, params);
            while (rs.next()) {
                Comment comment = new Comment();
                comment.setCommentId(rs.getInt("comment_id"));
                comment.setUsername(rs.getString("username"));
                comment.setNewsId(rs.getInt("news_id"));
                comment.setContent(rs.getString("content"));
                comment.setCreateTime(rs.getString("create_time"));
                list.add(comment);
            }
        } finally {
            if (rs != null) rs.close();
        }
        return list;
    }

    // 4. 新增评论（create_time自动生成）
    public boolean addComment(Comment comment) throws SQLException, ClassNotFoundException {
        String sql = "INSERT INTO news_comment (username, news_id, content, create_time) VALUES (?, ?, ?, ?)";
        String createTime = new Timestamp(System.currentTimeMillis()).toString().substring(0, 19);
        Object[] params = new Object[]{
                comment.getUsername(),
                comment.getNewsId(),
                comment.getContent(),
                createTime
        };
        return DbConnect.update(sql, params) > 0;
    }

    // 5. 更新评论（仅更新内容，不修改时间/关联信息）
    public boolean updateComment(Comment comment) throws SQLException, ClassNotFoundException {
        String sql = "UPDATE news_comment SET content=? WHERE comment_id=?";
        Object[] params = new Object[]{
                comment.getContent(),
                comment.getCommentId()
        };
        return DbConnect.update(sql, params) > 0;
    }

    // 6. 删除评论
    public boolean deleteComment(Integer commentId) throws SQLException, ClassNotFoundException {
        String sql = "DELETE FROM news_comment WHERE comment_id=?";
        Object[] params = new Object[]{commentId};
        return DbConnect.update(sql, params) > 0;
    }
}