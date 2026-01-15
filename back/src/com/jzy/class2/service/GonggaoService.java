package com.jzy.class2.service;

import com.jzy.class2.dao.GonggaoDao;
import com.jzy.class2.entity.Gonggao;

import java.sql.SQLException;
import java.util.List;


public class GonggaoService {
    private final GonggaoDao dao = new GonggaoDao();

    public List<Gonggao> getAllGonggao() throws SQLException, ClassNotFoundException {
        return dao.getAllGonggao();
    }

    public Gonggao getGonggaoById(Integer id) throws SQLException, ClassNotFoundException {
        if (id == null || id <= 0) return null;
        return dao.getGonggaoById(id);
    }

    public boolean addGonggao(Gonggao g) throws SQLException, ClassNotFoundException {
        if (g == null || g.getTitle() == null || g.getTitle().trim().isEmpty()) return false;
        if (g.getContent() == null || g.getContent().trim().isEmpty()) return false;
        return dao.addGonggao(g);
    }

    public boolean updateGonggao(Gonggao g) throws SQLException, ClassNotFoundException {
        if (g == null || g.getId() == null || g.getId() <= 0) return false;
        if (g.getTitle() == null || g.getTitle().trim().isEmpty()) return false;
        if (g.getContent() == null || g.getContent().trim().isEmpty()) return false;
        if (dao.getGonggaoById(g.getId()) == null) return false;
        return dao.updateGonggao(g);
    }

    public boolean deleteGonggao(Integer id) throws SQLException, ClassNotFoundException {
        if (id == null || id <= 0) return false;
        if (dao.getGonggaoById(id) == null) return false;
        return dao.deleteGonggao(id);
    }
}