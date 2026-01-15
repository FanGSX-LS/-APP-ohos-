package com.jzy.class2.dao;

import com.jzy.class2.entity.SysUser;
import com.jzy.class2.util.DbConnect;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

// 系统用户Dao层（add→address，表名admin_user）
public class SysUserDao {

    // 1. 查询所有用户（address字段）
    public List<SysUser> getAllUsers() throws SQLException, ClassNotFoundException {
        List<SysUser> list = new ArrayList<>();
        String sql = "SELECT username, password, realname, status, create_time, last_login, avater, address " +
                "FROM admin_user";
        ResultSet rs = null;
        try {
            rs = DbConnect.select(sql, null);
            while (rs.next()) {
                SysUser user = new SysUser();
                user.setUsername(rs.getString("username"));
                user.setPassword(rs.getString("password"));
                user.setRealname(rs.getString("realname"));
                user.setStatus(rs.getInt("status"));
                user.setCreateTime(rs.getString("create_time"));
                user.setLastLogin(rs.getString("last_login"));
                user.setAvater(rs.getString("avater"));
                user.setAddress(rs.getString("address")); // 替换add → address
                list.add(user);
            }
        } finally {
            if (rs != null) rs.close();
        }
        return list;
    }

    // 2. 根据用户名查询（address字段）
    public SysUser getUserByUsername(String username) throws SQLException, ClassNotFoundException {
        SysUser user = null;
        String sql = "SELECT username, password, realname, status, create_time, last_login, avater, address " +
                "FROM admin_user WHERE username=?";
        Object[] params = new Object[]{username};
        ResultSet rs = null;
        try {
            rs = DbConnect.select(sql, params);
            if (rs.next()) {
                user = new SysUser();
                user.setUsername(rs.getString("username"));
                user.setPassword(rs.getString("password"));
                user.setRealname(rs.getString("realname"));
                user.setStatus(rs.getInt("status"));
                user.setCreateTime(rs.getString("create_time"));
                user.setLastLogin(rs.getString("last_login"));
                user.setAvater(rs.getString("avater"));
                user.setAddress(rs.getString("address")); // 替换add → address
            }
        } finally {
            if (rs != null) rs.close();
        }
        return user;
    }

    // 3. 新增用户（address字段）
    public boolean addUser(SysUser user) throws SQLException, ClassNotFoundException {
        String sql = "INSERT INTO admin_user (username, password, realname, status, create_time, last_login, avater, address) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        String createTime = new Timestamp(System.currentTimeMillis()).toString().substring(0, 19);
        Object[] params = new Object[]{
                user.getUsername(),
                user.getPassword(),
                user.getRealname(),
                user.getStatus(),
                createTime,
                user.getLastLogin(),
                user.getAvater(),
                user.getAddress() // 替换add → address
        };
        return DbConnect.update(sql, params) > 0;
    }

    // 4. 全字段更新用户（address字段）
    public boolean updateUser(SysUser user) throws SQLException, ClassNotFoundException {
        String sql = "UPDATE admin_user SET password=?, realname=?, status=?, last_login=?, avater=?, address=? " +
                "WHERE username=?";
        Object[] params = new Object[]{
                user.getPassword(),
                user.getRealname(),
                user.getStatus(),
                user.getLastLogin(),
                user.getAvater(),
                user.getAddress(), // 替换add → address
                user.getUsername()
        };
        return DbConnect.update(sql, params) > 0;
    }

    // 5. 仅更新最后登录时间（无需修改）
    public boolean updateLastLogin(SysUser user) throws SQLException, ClassNotFoundException {
        String sql = "UPDATE admin_user SET last_login=? WHERE username=?";
        Object[] params = new Object[]{user.getLastLogin(), user.getUsername()};
        return DbConnect.update(sql, params) > 0;
    }

    // 6. 删除用户（无需修改）
    public boolean deleteUser(String username) throws SQLException, ClassNotFoundException {
        String sql = "DELETE FROM admin_user WHERE username=?";
        Object[] params = new Object[]{username};
        return DbConnect.update(sql, params) > 0;
    }
}