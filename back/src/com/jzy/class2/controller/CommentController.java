package com.jzy.class2.controller;

import com.jzy.class2.entity.Comment;
import com.jzy.class2.service.CommentService;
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

// 评论Controller（暴露所有接口，映射路径：/comment/*）
@WebServlet("/comment/*")
public class CommentController extends HttpServlet {
    private final CommentService service = new CommentService();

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

    // 1. 查询所有评论 /comment/list
    protected void list(HttpServletRequest req, HttpServletResponse resp) {
        List<Comment> list = null;
        try {
            list = service.getAllComments();
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        List<Comment> finalList = list;
        Result result = list == null || list.isEmpty() ?
                Result.build(null, ResultCodeEnum.DATA_NOT_FOUND) :
                Result.ok(new HashMap<>(){{put("commentList", finalList);}});
        WebUtil.writeJson(resp, result);
    }

    // 2. 根据评论ID查询 /comment/getById
    protected void getById(HttpServletRequest req, HttpServletResponse resp) {
        String idStr = req.getParameter("commentId");
        if (idStr == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Integer commentId;
        try {
            commentId = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Comment comment = null;
        try {
            comment = service.getCommentById(commentId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        Comment finalComment = comment;
        Result result = comment == null ?
                Result.build(null, ResultCodeEnum.DATA_NOT_FOUND) :
                Result.ok(new HashMap<>(){{put("comment", finalComment);}});
        WebUtil.writeJson(resp, result);
    }

    // 3. 根据news_id查询评论 /comment/getByNewsId
    protected void getByNewsId(HttpServletRequest req, HttpServletResponse resp) {
        String newsIdStr = req.getParameter("newsId");
        if (newsIdStr == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Integer newsId;
        try {
            newsId = Integer.parseInt(newsIdStr);
        } catch (NumberFormatException e) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        List<Comment> list = null;
        try {
            list = service.getCommentsByNewsId(newsId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        List<Comment> finalList = list;
        Result result = list == null || list.isEmpty() ?
                Result.build(null, ResultCodeEnum.DATA_NOT_FOUND) :
                Result.ok(new HashMap<>(){{put("commentList", finalList);}});
        WebUtil.writeJson(resp, result);
    }

    // 4. 新增评论 /comment/add
    protected void add(HttpServletRequest req, HttpServletResponse resp) {
        String username = req.getParameter("username");
        String newsIdStr = req.getParameter("newsId");
        String content = req.getParameter("content");

        if (username == null || newsIdStr == null || content == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Integer newsId;
        try {
            newsId = Integer.parseInt(newsIdStr);
        } catch (NumberFormatException e) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }

        Comment comment = new Comment();
        comment.setUsername(username);
        comment.setNewsId(newsId);
        comment.setContent(content);

        boolean success = false;
        try {
            success = service.addComment(comment);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }

        Result result = success ?
                Result.ok(new HashMap<>(){{put("msg", "新增评论成功");}}) :
                Result.build(null, ResultCodeEnum.ADD_ERROR);
        WebUtil.writeJson(resp, result);
    }

    // 5. 更新评论 /comment/update
    protected void update(HttpServletRequest req, HttpServletResponse resp) {
        String idStr = req.getParameter("commentId");
        String content = req.getParameter("content");

        if (idStr == null || content == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Integer commentId;
        try {
            commentId = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }

        Comment comment = new Comment();
        comment.setCommentId(commentId);
        comment.setContent(content);

        boolean success = false;
        try {
            success = service.updateComment(comment);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }

        Result result = success ?
                Result.ok(new HashMap<>(){{put("msg", "更新评论成功");}}) :
                Result.build(null, ResultCodeEnum.UPDATE_ERROR);
        WebUtil.writeJson(resp, result);
    }

    // 6. 删除评论 /comment/delete
    protected void delete(HttpServletRequest req, HttpServletResponse resp) {
        String idStr = req.getParameter("commentId");
        if (idStr == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Integer commentId;
        try {
            commentId = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }

        boolean success = false;
        try {
            success = service.deleteComment(commentId);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }

        Result result = success ?
                Result.ok(new HashMap<>(){{put("msg", "删除评论成功");}}) :
                Result.build(null, ResultCodeEnum.DELETE_ERROR);
        WebUtil.writeJson(resp, result);
    }
}