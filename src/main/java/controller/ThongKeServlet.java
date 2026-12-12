package controller;

import dao.ThongKeDAO;
import entity.ThongKeDoanhThu;
import entity.ThongKeSanPham;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Date;
import java.time.LocalDate;
import java.util.List;

@WebServlet("/manager/thong-ke")
public class ThongKeServlet extends HttpServlet {
    private final ThongKeDAO thongKeDAO = new ThongKeDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        LocalDate now = LocalDate.now();
        LocalDate defaultFrom = now.minusDays(30);

        String tuNgayStr = req.getParameter("tuNgay");
        String denNgayStr = req.getParameter("denNgay");

        Date tuNgay = (tuNgayStr != null && !tuNgayStr.isEmpty())
                ? Date.valueOf(tuNgayStr) : Date.valueOf(defaultFrom);
        Date denNgay = (denNgayStr != null && !denNgayStr.isEmpty())
                ? Date.valueOf(denNgayStr) : Date.valueOf(now);

        List<ThongKeSanPham> top5SanPham = thongKeDAO.getTop5BanChay(tuNgay, denNgay);
        List<ThongKeDoanhThu> listDoanhThu = thongKeDAO.getDoanhThuTheoNgay(tuNgay, denNgay);
        Object[] kpi = thongKeDAO.getTongQuanKPI(tuNgay, denNgay);

        req.setAttribute("tuNgay", tuNgay.toString());
        req.setAttribute("denNgay", denNgay.toString());
        req.setAttribute("top5SanPham", top5SanPham);
        req.setAttribute("listDoanhThu", listDoanhThu);
        req.setAttribute("tongDoanhThu", kpi[0]);
        req.setAttribute("donThanhCong", kpi[1]);
        req.setAttribute("donDaHuy", kpi[2]);

        req.getRequestDispatcher("/WEB-INF/views/thongke/index.jsp").forward(req, resp);
    }
}