package com.jzy.class2.controller;

import com.jzy.class2.entity.Gonggao;
import com.jzy.class2.service.GonggaoService;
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

// 公告Controller（映射路径：/gonggao/*）
@WebServlet("/gonggao/*")
public class GonggaoController extends HttpServlet {
    private final GonggaoService service = new GonggaoService();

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

    // 查询所有公告 /gonggao/list
    protected void list(HttpServletRequest req, HttpServletResponse resp) {
        List<Gonggao> list = null;
        try {
            list = service.getAllGonggao();
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        List<Gonggao> finalList = list;
        Result result = list == null || list.isEmpty() ?
                Result.build(null, ResultCodeEnum.DATA_NOT_FOUND) :
                Result.ok(new HashMap<>(){{put("gonggaoList", finalList);}});
        WebUtil.writeJson(resp, result);
    }

    //  根据ID查询公告 /gonggao/getById
    protected void getById(HttpServletRequest req, HttpServletResponse resp) {
        String idStr = req.getParameter("id");
        if (idStr == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Integer id;
        try {
            id = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Gonggao g = null;
        try {
            g = service.getGonggaoById(id);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        Gonggao finalG = g;
        Result result = g == null ?
                Result.build(null, ResultCodeEnum.DATA_NOT_FOUND) :
                Result.ok(new HashMap<>(){{put("gonggao", finalG);}});
        WebUtil.writeJson(resp, result);
    }

    // 新增公告 /gonggao/add
    protected void add(HttpServletRequest req, HttpServletResponse resp) {
        String title = req.getParameter("title");
        String content = req.getParameter("content");
        if (title == null || content == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Gonggao g = new Gonggao();
        g.setTitle(title.trim());
        g.setContent(content.trim());
        boolean success = false;
        try {
            success = service.addGonggao(g);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        Result result = success ?
                Result.ok(new HashMap<>(){{put("msg", "新增公告成功");}}) :
                Result.build(null, ResultCodeEnum.ADD_ERROR);
        WebUtil.writeJson(resp, result);
    }

    // 更新公告 /gonggao/update
    protected void update(HttpServletRequest req, HttpServletResponse resp) {
        String idStr = req.getParameter("id");
        String title = req.getParameter("title");
        String content = req.getParameter("content");
        String datetime = req.getParameter("datetime");
        if (idStr == null || title == null || content == null || datetime == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Integer id;
        try {
            id = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Gonggao g = new Gonggao();
        g.setId(id);
        g.setTitle(title.trim());
        g.setContent(content.trim());
        g.setDatetime(datetime.trim());
        boolean success = false;
        try {
            success = service.updateGonggao(g);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        Result result = success ?
                Result.ok(new HashMap<>(){{put("msg", "更新公告成功");}}) :
                Result.build(null, ResultCodeEnum.UPDATE_ERROR);
        WebUtil.writeJson(resp, result);
    }

    // 删除公告 /gonggao/delete
    protected void delete(HttpServletRequest req, HttpServletResponse resp) {
        String idStr = req.getParameter("id");
        if (idStr == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Integer id;
        try {
            id = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        boolean success = false;
        try {
            success = service.deleteGonggao(id);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        Result result = success ?
                Result.ok(new HashMap<>(){{put("msg", "删除公告成功");}}) :
                Result.build(null, ResultCodeEnum.DELETE_ERROR);
        WebUtil.writeJson(resp, result);
    }
}