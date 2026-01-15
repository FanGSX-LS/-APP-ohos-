package com.jzy.class2.dao;

import com.jzy.class2.entity.Gonggao;
import com.jzy.class2.util.DbConnect;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

// 公告Dao层（操作gonggao表）
public class GonggaoDao {

    // 查询所有公告
    public List<Gonggao> getAllGonggao() throws SQLException, ClassNotFoundException {
        List<Gonggao> list = new ArrayList<>();
        String sql = "SELECT id, title, content, datetime FROM gonggao ORDER BY datetime DESC";
        ResultSet rs = null;
        try {
            rs = DbConnect.select(sql, null);
            while (rs.next()) {
                Gonggao g = new Gonggao();
                g.setId(rs.getInt("id"));
                g.setTitle(rs.getString("title"));
                g.setContent(rs.getString("content"));
                g.setDatetime(rs.getString("datetime"));
                list.add(g);
            }
        } finally {
            if (rs != null) rs.close();
        }
        return list;
    }

    // 根据ID查询公告
    public Gonggao getGonggaoById(Integer id) throws SQLException, ClassNotFoundException {
        Gonggao g = null;
        String sql = "SELECT id, title, content, datetime FROM gonggao WHERE id=?";
        Object[] params = new Object[]{id};
        ResultSet rs = null;
        try {
            rs = DbConnect.select(sql, params);
            if (rs.next()) {
                g = new Gonggao();
                g.setId(rs.getInt("id"));
                g.setTitle(rs.getString("title"));
                g.setContent(rs.getString("content"));
                g.setDatetime(rs.getString("datetime"));
            }
        } finally {
            if (rs != null) rs.close();
        }
        return g;
    }

    //  新增公告（datetime自动生成当前时间）
    public boolean addGonggao(Gonggao g) throws SQLException, ClassNotFoundException {
        String sql = "INSERT INTO gonggao (title, content, datetime) VALUES (?, ?, ?)";
        // 生成当前时间（适配datetime类型）
        String now = new Timestamp(System.currentTimeMillis()).toString().substring(0, 19);
        Object[] params = new Object[]{
                g.getTitle(),
                g.getContent(),
                now
        };
        return DbConnect.update(sql, params) > 0;
    }

    // 更新公告
    public boolean updateGonggao(Gonggao g) throws SQLException, ClassNotFoundException {
        String sql = "UPDATE gonggao SET title=?, content=?, datetime=? WHERE id=?";
        Object[] params = new Object[]{
                g.getTitle(),
                g.getContent(),
                g.getDatetime(),
                g.getId()
        };
        return DbConnect.update(sql, params) > 0;
    }

    //  删除公告
    public boolean deleteGonggao(Integer id) throws SQLException, ClassNotFoundException {
        String sql = "DELETE FROM gonggao WHERE id=?";
        Object[] params = new Object[]{id};
        return DbConnect.update(sql, params) > 0;
    }
}