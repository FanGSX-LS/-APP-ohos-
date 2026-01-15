package com.jzy.class2.service;

import com.jzy.class2.dao.SysUserDao;
import com.jzy.class2.entity.SysUser;

import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.List;

// 系统用户Service层（add→address）
public class SysUserService {
    private final SysUserDao dao = new SysUserDao();
    private final List<Integer> VALID_STATUS = List.of(0, 1);

    // 1. 查询所有用户
    public List<SysUser> getAllUsers() throws SQLException, ClassNotFoundException {
        return dao.getAllUsers();
    }

    // 2. 根据用户名查询
    public SysUser getUserByUsername(String username) throws SQLException, ClassNotFoundException {
        if (username == null || username.trim().isEmpty()) return null;
        return dao.getUserByUsername(username.trim());
    }

    // 3. 新增用户（address字段处理）
    public boolean addUser(SysUser user) throws SQLException, ClassNotFoundException {
        if (user == null) return false;
        // 必传字段校验
        if (user.getUsername() == null || user.getUsername().trim().isEmpty()) return false;
        if (user.getPassword() == null || user.getPassword().trim().isEmpty()) return false;
        if (user.getRealname() == null || user.getRealname().trim().isEmpty()) return false;
        if (user.getStatus() == null || !VALID_STATUS.contains(user.getStatus())) return false;
        // 用户名唯一性校验
        if (dao.getUserByUsername(user.getUsername().trim()) != null) return false;
        // 字段trim处理（add→address）
        user.setUsername(user.getUsername().trim());
        user.setPassword(user.getPassword().trim());
        user.setRealname(user.getRealname().trim());
        user.setLastLogin(user.getLastLogin() == null ? null : user.getLastLogin().trim());
        user.setAvater(user.getAvater() == null ? null : user.getAvater().trim());
        user.setAddress(user.getAddress() == null ? null : user.getAddress().trim()); // 替换add → address
        return dao.addUser(user);
    }

    // 4. 更新用户（address字段处理）
    public boolean updateUser(SysUser user) throws SQLException, ClassNotFoundException {
        if (user == null || user.getUsername() == null || user.getUsername().trim().isEmpty()) return false;
        // 必传字段校验
        if (user.getPassword() == null || user.getPassword().trim().isEmpty()) return false;
        if (user.getRealname() == null || user.getRealname().trim().isEmpty()) return false;
        if (user.getStatus() == null || !VALID_STATUS.contains(user.getStatus())) return false;
        // 校验用户存在
        if (dao.getUserByUsername(user.getUsername().trim()) == null) return false;
        // 字段trim处理（add→address）
        user.setUsername(user.getUsername().trim());
        user.setPassword(user.getPassword().trim());
        user.setRealname(user.getRealname().trim());
        user.setLastLogin(user.getLastLogin() == null ? null : user.getLastLogin().trim());
        user.setAvater(user.getAvater() == null ? null : user.getAvater().trim());
        user.setAddress(user.getAddress() == null ? null : user.getAddress().trim()); // 替换add → address
        return dao.updateUser(user);
    }

    // 5. 删除用户
    public boolean deleteUser(String username) throws SQLException, ClassNotFoundException {
        if (username == null || username.trim().isEmpty()) return false;
        if (dao.getUserByUsername(username.trim()) == null) return false;
        return dao.deleteUser(username.trim());
    }

    // 6. 登录校验
    public SysUser login(String username, String password) throws SQLException, ClassNotFoundException {
        if (username == null || username.trim().isEmpty() || password == null || password.trim().isEmpty()) {
            return null;
        }
        SysUser user = dao.getUserByUsername(username.trim());
        if (user != null && password.trim().equals(user.getPassword())) {
            return user;
        }
        return null;
    }

    // 7. 更新最后登录时间
    public boolean updateLastLogin(String username) throws SQLException, ClassNotFoundException {
        if (username == null || username.trim().isEmpty()) {
            return false;
        }
        SysUser user = new SysUser();
        user.setUsername(username.trim());
        user.setLastLogin(new Timestamp(System.currentTimeMillis()).toString().substring(0, 19));
        return dao.updateLastLogin(user);
    }
}