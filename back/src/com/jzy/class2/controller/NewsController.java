package com.jzy.class2.controller;

import com.jzy.class2.entity.News;
import com.jzy.class2.service.NewsService;
import com.jzy.class2.util.Result;
import com.jzy.class2.util.ResultCodeEnum;
import com.jzy.class2.util.WebUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.lang.reflect.Method;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;

// 新闻Controller（映射路径：/news/*）
@WebServlet("/news/*")
public class NewsController extends HttpServlet {
    private final NewsService service = new NewsService();

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");
        String methodName = req.getRequestURI().split("/")[req.getRequestURI().split("/").length - 1];
        try {
            Method method = this.getClass().getDeclaredMethod(methodName, HttpServletRequest.class, HttpServletResponse.class);
            method.setAccessible(true);
            method.invoke(this, req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.ERROR));
        }
    }

    // 1. 查询所有新闻 /news/list
    protected void list(HttpServletRequest req, HttpServletResponse resp) {
        List<News> list = null;
        try {
            list = service.getAllNews();
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        List<News> finalList = list;
        Result result = list == null || list.isEmpty() ?
                Result.build(null, ResultCodeEnum.DATA_NOT_FOUND) :
                Result.ok(new HashMap<>(){{put("newsList", finalList);}});
        WebUtil.writeJson(resp, result);
    }

    // 2. 根据ID查询新闻 /news/getById
    protected void getById(HttpServletRequest req, HttpServletResponse resp) {
        String idStr = req.getParameter("newsId");
        if (idStr == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Integer newsId;
        try {
            newsId = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        News news = null;
        try {
            news = service.getNewsById(newsId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        News finalNews = news;
        Result result = news == null ?
                Result.build(null, ResultCodeEnum.DATA_NOT_FOUND) :
                Result.ok(new HashMap<>(){{put("news", finalNews);}});
        WebUtil.writeJson(resp, result);
    }

    // 3. 新增新闻 /news/add
    protected void add(HttpServletRequest req, HttpServletResponse resp) {
        String username = req.getParameter("username");
        String title = req.getParameter("title");
        String content = req.getParameter("content");
        String image = req.getParameter("image");

        if (username == null || content == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }

        News news = new News();
        news.setUsername(username);
        news.setTitle(title); // 允许为null
        news.setContent(content);
        news.setImage(image);

        boolean success = false;
        try {
            success = service.addNews(news);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }

        Result result = success ?
                Result.ok(new HashMap<>(){{put("msg", "新增新闻成功");}}) :
                Result.build(null, ResultCodeEnum.ADD_ERROR);
        WebUtil.writeJson(resp, result);
    }

    // 4. 更新新闻 /news/update
    protected void update(HttpServletRequest req, HttpServletResponse resp) {
        String idStr = req.getParameter("newsId");
        String username = req.getParameter("username");
        String title = req.getParameter("title");
        String content = req.getParameter("content");
        String image = req.getParameter("image");

        if (idStr == null || username == null || content == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Integer newsId;
        try {
            newsId = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }

        News news = new News();
        news.setNewsId(newsId);
        news.setUsername(username);
        news.setTitle(title);
        news.setContent(content);
        news.setImage(image);

        boolean success = false;
        try {
            success = service.updateNews(news);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }

        Result result = success ?
                Result.ok(new HashMap<>(){{put("msg", "更新新闻成功");}}) :
                Result.build(null, ResultCodeEnum.UPDATE_ERROR);
        WebUtil.writeJson(resp, result);
    }

    // 5. 删除新闻 /news/delete
    protected void delete(HttpServletRequest req, HttpServletResponse resp) {
        String idStr = req.getParameter("newsId");
        if (idStr == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Integer newsId;
        try {
            newsId = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }

        boolean success = false;
        try {
            success = service.deleteNews(newsId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }

        Result result = success ?
                Result.ok(new HashMap<>(){{put("msg", "删除新闻成功");}}) :
                Result.build(null, ResultCodeEnum.DELETE_ERROR);
        WebUtil.writeJson(resp, result);
    }
}