package com.jzy.class2.service;

import com.jzy.class2.dao.NewsDao;
import com.jzy.class2.dao.SysUserDao;
import com.jzy.class2.entity.News;

import java.sql.SQLException;
import java.util.List;

// 新闻Service层
public class NewsService {
    private final NewsDao newsDao = new NewsDao();
    private final SysUserDao userDao = new SysUserDao(); // 关联admin_user表校验

    // 1. 查询所有新闻
    public List<News> getAllNews() throws SQLException, ClassNotFoundException {
        return newsDao.getAllNews();
    }

    // 2. 根据ID查询新闻
    public News getNewsById(Integer newsId) throws SQLException, ClassNotFoundException {
        if (newsId == null || newsId <= 0) return null;
        return newsDao.getNewsById(newsId);
    }

    public boolean addNews(News news) throws SQLException, ClassNotFoundException {
        if (news == null) return false;
        // 必传字段校验：仅保留用户名、内容（标题改为可选）
        if (news.getUsername() == null || news.getUsername().trim().isEmpty()) return false;
        if (news.getContent() == null || news.getContent().trim().isEmpty()) return false;
        // 校验发布用户存在
        if (userDao.getUserByUsername(news.getUsername().trim()) == null) return false;
        // 字段trim处理（标题为空则保留null）
        news.setUsername(news.getUsername().trim());
        news.setTitle(news.getTitle() == null ? null : news.getTitle().trim()); // 标题可选
        news.setContent(news.getContent().trim());
        news.setImage(news.getImage() == null ? null : news.getImage().trim());
        return newsDao.addNews(news);
    }

    // 4. 更新新闻（移除标题非空校验）
    public boolean updateNews(News news) throws SQLException, ClassNotFoundException {
        if (news == null || news.getNewsId() == null || news.getNewsId() <= 0) return false;
        // 必传字段校验：仅保留用户名、内容（标题改为可选）
        if (news.getUsername() == null || news.getUsername().trim().isEmpty()) return false;
        if (news.getContent() == null || news.getContent().trim().isEmpty()) return false;
        // 校验新闻和用户存在
        if (newsDao.getNewsById(news.getNewsId()) == null) return false;
        if (userDao.getUserByUsername(news.getUsername().trim()) == null) return false;
        // 字段trim处理（标题为空则保留null）
        news.setUsername(news.getUsername().trim());
        news.setTitle(news.getTitle() == null ? null : news.getTitle().trim()); // 标题可选
        news.setContent(news.getContent().trim());
        news.setImage(news.getImage() == null ? null : news.getImage().trim());
        return newsDao.updateNews(news);
    }


    // 5. 删除新闻
    public boolean deleteNews(Integer newsId) throws SQLException, ClassNotFoundException {
        if (newsId == null || newsId <= 0) return false;
        if (newsDao.getNewsById(newsId) == null) return false;
        return newsDao.deleteNews(newsId);
    }
}