package com.jzy.class2.dao;

import com.jzy.class2.entity.News;
import com.jzy.class2.util.DbConnect;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

// 新闻Dao层（操作news表）
public class NewsDao {

    // 1. 查询所有新闻
    public List<News> getAllNews() throws SQLException, ClassNotFoundException {
        List<News> list = new ArrayList<>();
        String sql = "SELECT news_id, username, title, content, image, create_time FROM news ORDER BY create_time DESC";
        ResultSet rs = null;
        try {
            rs = DbConnect.select(sql, null);
            while (rs.next()) {
                News news = new News();
                news.setNewsId(rs.getInt("news_id"));
                news.setUsername(rs.getString("username"));
                news.setTitle(rs.getString("title"));
                news.setContent(rs.getString("content"));
                news.setImage(rs.getString("image"));
                news.setCreateTime(rs.getString("create_time"));
                list.add(news);
            }
        } finally {
            if (rs != null) rs.close();
        }
        return list;
    }

    // 2. 根据新闻ID查询
    public News getNewsById(Integer newsId) throws SQLException, ClassNotFoundException {
        News news = null;
        String sql = "SELECT news_id, username, title, content, image, create_time FROM news WHERE news_id=?";
        Object[] params = new Object[]{newsId};
        ResultSet rs = null;
        try {
            rs = DbConnect.select(sql, params);
            if (rs.next()) {
                news = new News();
                news.setNewsId(rs.getInt("news_id"));
                news.setUsername(rs.getString("username"));
                news.setTitle(rs.getString("title"));
                news.setContent(rs.getString("content"));
                news.setImage(rs.getString("image"));
                news.setCreateTime(rs.getString("create_time"));
            }
        } finally {
            if (rs != null) rs.close();
        }
        return news;
    }

    // 3. 新增新闻（create_time自动生成）
    public boolean addNews(News news) throws SQLException, ClassNotFoundException {
        String sql = "INSERT INTO news (username, title, content, image, create_time) VALUES (?, ?, ?, ?, ?)";
        String createTime = new Timestamp(System.currentTimeMillis()).toString().substring(0, 19);
        Object[] params = new Object[]{
                news.getUsername(),
                news.getTitle(),
                news.getContent(),
                news.getImage(),
                createTime
        };
        return DbConnect.update(sql, params) > 0;
    }

    // 4. 更新新闻（不更新发布时间）
    public boolean updateNews(News news) throws SQLException, ClassNotFoundException {
        String sql = "UPDATE news SET username=?, title=?, content=?, image=? WHERE news_id=?";
        Object[] params = new Object[]{
                news.getUsername(),
                news.getTitle(),
                news.getContent(),
                news.getImage(),
                news.getNewsId()
        };
        return DbConnect.update(sql, params) > 0;
    }

    // 5. 删除新闻
    public boolean deleteNews(Integer newsId) throws SQLException, ClassNotFoundException {
        String sql = "DELETE FROM news WHERE news_id=?";
        Object[] params = new Object[]{newsId};
        return DbConnect.update(sql, params) > 0;
    }
}