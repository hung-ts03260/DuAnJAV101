package controller;

import dao.DanhMucDAO;
import dao.SanPhamDAO;
import dao.SanPhamKichCoDAO;
import entity.DanhMuc;
import entity.SanPham;
import entity.SanPhamKichCo;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import util.ParamUtil;

@WebServlet({"/manager/trang-chu", "/nhan-vien/trang-chu"})
public class HomeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final DanhMucDAO danhMucDAO = new DanhMucDAO();
    private final SanPhamKichCoDAO spkcDAO = new SanPhamKichCoDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        spkcDAO.seedDefaultStockIfEmpty(10);

        String keyword = ParamUtil.getString(req, "q", "");
        if (keyword.trim().isEmpty()) {
            keyword = ParamUtil.getString(req, "keyword", "");
        }
        int maDM = ParamUtil.getInt(req, "maDM", 0);

        List<SanPham> list = sanPhamDAO.search(keyword, maDM);
        List<DanhMuc> danhMucList = danhMucDAO.findAll();

        Map<String, List<SanPhamKichCo>> mapVariants = new HashMap<>();
        for (SanPhamKichCo v : spkcDAO.findAllAvailable()) {
            mapVariants.computeIfAbsent(v.getMaSP(), k -> new ArrayList<>()).add(v);
        }

        req.setAttribute("list", list);
        req.setAttribute("danhMucList", danhMucList);
        req.setAttribute("mapVariants", mapVariants);
        req.setAttribute("keyword", keyword);
        req.setAttribute("selectedDM", maDM);
        req.getRequestDispatcher("/WEB-INF/views/home/trangchu.jsp").forward(req, resp);
    }
}