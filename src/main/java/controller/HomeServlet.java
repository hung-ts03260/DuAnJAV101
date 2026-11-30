package controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;

import dao.DanhMucDAO;
import dao.SanPhamDAO;
import entity.SanPham;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet({"/manager/trang-chu", "/nhan-vien/trang-chu"})
public class HomeServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final DanhMucDAO danhMucDAO = new DanhMucDAO();

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String q = request.getParameter("q");
        if (q == null) q = "";
        q = q.trim().toLowerCase(Locale.ROOT);

        int maDM = 0;
        try {
            maDM = Integer.parseInt(
                request.getParameter("maDM"));
        } catch (NumberFormatException e) {
            maDM = 0;
        }

        List<SanPham> danhSach = new ArrayList<>();

        for (SanPham sp : sanPhamDAO.findAll()) {

            // Chi hien san pham dang ban
            if (!sp.isTrangThai()) continue;

            // Loc danh muc
            if (maDM > 0 && sp.getMaDM() != maDM) continue;

            // Tim kiem
            String thongTin = (
                String.valueOf(sp.getTenSP()) + " " +
                String.valueOf(sp.getThuongHieu())
            ).toLowerCase(Locale.ROOT);

            if (!thongTin.contains(q)) continue;

            danhSach.add(sp);
        }

        // Sap xep ma san pham tang dan
        danhSach.sort(
            Comparator.comparingInt(SanPham::getMaSP));

        request.setAttribute("list", danhSach);
        request.setAttribute("danhMucList",
                danhMucDAO.findAll());
        request.setAttribute("keyword", q);
        request.setAttribute("selectedDM", maDM);

        request.getRequestDispatcher(
            "/WEB-INF/views/home/trangchu.jsp"
        ).forward(request, response);
    }
}