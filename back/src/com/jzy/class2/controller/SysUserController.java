package com.jzy.class2.controller;

import com.jzy.class2.entity.SysUser;
import com.jzy.class2.service.SysUserService;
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

// 系统用户Controller（add→address，表名admin_user）
@WebServlet("/user/*")
public class SysUserController extends HttpServlet {
    private final SysUserService service = new SysUserService();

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

    // 1. 登录接口
    protected void login(HttpServletRequest req, HttpServletResponse resp) {
        String username = req.getParameter("name");
        String password = req.getParameter("pass");
        if (username == null || password == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        SysUser loginUser = null;
        try {
            loginUser = service.login(username, password);
            if (loginUser != null) {
                service.updateLastLogin(username);
                loginUser.setPassword("");
            }
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        SysUser finalLoginUser = loginUser;
        Result result = loginUser != null ?
                Result.ok(new HashMap<>(){{put("msg", "登录成功"); put("loginUser", finalLoginUser);}}) :
                Result.build(null, ResultCodeEnum.USERNAME_ERROR);
        WebUtil.writeJson(resp, result);
    }

    // 2. 查询所有用户
    protected void list(HttpServletRequest req, HttpServletResponse resp) {
        List<SysUser> list = null;
        try {
            list = service.getAllUsers();
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        if (list != null) list.forEach(user -> user.setPassword(""));
        List<SysUser> finalList = list;
        Result result = list == null || list.isEmpty() ?
                Result.build(null, ResultCodeEnum.DATA_NOT_FOUND) :
                Result.ok(new HashMap<>(){{put("userList", finalList);}});
        WebUtil.writeJson(resp, result);
    }

    // 3. 根据用户名查询
    protected void getByUsername(HttpServletRequest req, HttpServletResponse resp) {
        String username = req.getParameter("username");
        if (username == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        SysUser user = null;
        try {
            user = service.getUserByUsername(username);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        if (user != null) user.setPassword("");
        SysUser finalUser = user;
        Result result = user == null ?
                Result.build(null, ResultCodeEnum.DATA_NOT_FOUND) :
                Result.ok(new HashMap<>(){{put("user", finalUser);}});
        WebUtil.writeJson(resp, result);
    }

    // 4. 新增用户（add→address参数）
    protected void add(HttpServletRequest req, HttpServletResponse resp) {
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String realname = req.getParameter("realname");
        String statusStr = req.getParameter("status");
        String lastLogin = req.getParameter("lastLogin");
        String avater = req.getParameter("avater");
        String address = req.getParameter("address"); // 替换add → address

        if (username == null || password == null || realname == null || statusStr == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Integer status;
        try {
            status = Integer.parseInt(statusStr);
        } catch (NumberFormatException e) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }

        SysUser user = new SysUser();
        user.setUsername(username);
        user.setPassword(password);
        user.setRealname(realname);
        user.setStatus(status);
        user.setLastLogin(lastLogin);
        user.setAvater(avater);
        user.setAddress(address); // 替换add → address

        boolean success = false;
        try {
            success = service.addUser(user);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        Result result = success ?
                Result.ok(new HashMap<>(){{put("msg", "新增用户成功");}}) :
                Result.build(null, ResultCodeEnum.ADD_ERROR);
        WebUtil.writeJson(resp, result);
    }

    // 5. 更新用户（add→address参数）
    protected void update(HttpServletRequest req, HttpServletResponse resp) {
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String realname = req.getParameter("realname");
        String statusStr = req.getParameter("status");
        String lastLogin = req.getParameter("lastLogin");
        String avater = req.getParameter("avater");
        String address = req.getParameter("address"); // 替换add → address

        if (username == null || password == null || realname == null || statusStr == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        Integer status;
        try {
            status = Integer.parseInt(statusStr);
        } catch (NumberFormatException e) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }

        SysUser user = new SysUser();
        user.setUsername(username);
        user.setPassword(password);
        user.setRealname(realname);
        user.setStatus(status);
        user.setLastLogin(lastLogin);
        user.setAvater(avater);
        user.setAddress(address); // 替换add → address

        boolean success = false;
        try {
            success = service.updateUser(user);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        Result result = success ?
                Result.ok(new HashMap<>(){{put("msg", "更新用户成功");}}) :
                Result.build(null, ResultCodeEnum.UPDATE_ERROR);
        WebUtil.writeJson(resp, result);
    }

    // 6. 删除用户
    protected void delete(HttpServletRequest req, HttpServletResponse resp) {
        String username = req.getParameter("username");
        if (username == null) {
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.PARAM_ERROR));
            return;
        }
        boolean success = false;
        try {
            success = service.deleteUser(username);
        } catch (SQLException | ClassNotFoundException e) {
            e.printStackTrace();
            WebUtil.writeJson(resp, Result.build(null, ResultCodeEnum.DB_ERROR));
            return;
        }
        Result result = success ?
                Result.ok(new HashMap<>(){{put("msg", "删除用户成功");}}) :
                Result.build(null, ResultCodeEnum.DELETE_ERROR);
        WebUtil.writeJson(resp, result);
    }
}