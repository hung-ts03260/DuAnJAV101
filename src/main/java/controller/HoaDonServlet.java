package controller;

import dao.HoaDonDAO;
import entity.HoaDonInfo;
import entity.TaiKhoan;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import util.AuthUtil;
import util.ParamUtil;

@WebServlet({"/manager/hoa-don", "/nhan-vien/hoa-don"})
public class HoaDonServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final HoaDonDAO hoaDonDAO = new HoaDonDAO();

    private TaiKhoan resolveUser(HttpServletRequest req) {
        TaiKhoan u = AuthUtil.getUser(req);
        if (u != null) return u;
        HttpSession session = req.getSession(false);
        if (session == null) return null;
        String[] keys = {"user", "taiKhoan", "account", "currentUser", "loggedInUser"};
        for (String k : keys) {
            Object obj = session.getAttribute(k);
            if (obj instanceof TaiKhoan) return (TaiKhoan) obj;
        }
        return null;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!AuthUtil.isAuthenticated(req)) {
            resp.sendRedirect(req.getContextPath() + "/dang-nhap");
            return;
        }

        boolean isManager = AuthUtil.isManager(req);
        TaiKhoan currentUser = resolveUser(req);
        int currentMaNV = (currentUser != null && currentUser.getMaNV() > 0) ? currentUser.getMaNV() : -1;
        String baseUrl = req.getContextPath() + (isManager ? "/manager/hoa-don" : "/nhan-vien/hoa-don");

        String action = ParamUtil.getString(req, "action", "");
        if ("detail".equals(action)) {
            int maHD = ParamUtil.getInt(req, "id", 0);
            HoaDonInfo hoaDon = hoaDonDAO.findHoaDonById(maHD);
            if (hoaDon == null) {
                req.getSession().setAttribute("hdError", "Không tìm thấy hóa đơn #" + maHD + "!");
                resp.sendRedirect(baseUrl);
                return;
            }

            if (!isManager && hoaDon.getMaNV() != currentMaNV) {
                req.getSession().setAttribute("hdError", "Bạn chỉ được xem hóa đơn do chính mình lập!");
                resp.sendRedirect(baseUrl);
                return;
            }

            req.setAttribute("isManager", isManager);
            req.setAttribute("hoaDon", hoaDon);
            req.setAttribute("chiTietList", hoaDonDAO.getChiTietByMaHD(maHD));
            req.getRequestDispatcher("/WEB-INF/views/hoadon/detail.jsp").forward(req, resp);
            return;
        }

        String keyword = ParamUtil.getString(req, "q", "");
        String tuNgay = ParamUtil.getString(req, "tuNgay", "");
        String denNgay = ParamUtil.getString(req, "denNgay", "");
        String trangThai = ParamUtil.getString(req, "trangThai", "");

        Integer filterMaNV = isManager ? null : currentMaNV;
        List<HoaDonInfo> list = hoaDonDAO.searchHoaDon(filterMaNV, keyword, tuNgay, denNgay, trangThai);

        double tongDoanhThuLoc = 0;
        int soDonHoanThanh = 0;
        for (HoaDonInfo hd : list) {
            if (hd.isTrangThai()) {
                tongDoanhThuLoc += hd.getTongTien();
                soDonHoanThanh++;
            }
        }

        req.setAttribute("isManager", isManager);
        req.setAttribute("list", list);
        req.setAttribute("tongDoanhThuLoc", tongDoanhThuLoc);
        req.setAttribute("soDonHoanThanh", soDonHoanThanh);
        req.setAttribute("keyword", keyword);
        req.setAttribute("tuNgay", tuNgay);
        req.setAttribute("denNgay", denNgay);
        req.setAttribute("trangThai", trangThai);

        req.getRequestDispatcher("/WEB-INF/views/hoadon/list.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        if (!AuthUtil.isAuthenticated(req)) {
            resp.sendRedirect(req.getContextPath() + "/dang-nhap");
            return;
        }

        boolean isManager = AuthUtil.isManager(req);
        String baseUrl = req.getContextPath() + (isManager ? "/manager/hoa-don" : "/nhan-vien/hoa-don");
        HttpSession session = req.getSession();

        String action = ParamUtil.getString(req, "action", "");
        if ("cancel".equals(action)) {
            if (!isManager) {
                session.setAttribute("hdError", "Chỉ Quản lý mới có quyền hủy hóa đơn!");
                resp.sendRedirect(baseUrl);
                return;
            }
            int maHD = ParamUtil.getInt(req, "maHD", 0);
            if (maHD > 0 && hoaDonDAO.huyHoaDon(maHD)) {
                session.setAttribute("hdSuccess", "Đã hủy Hóa đơn #" + maHD + " và hoàn lại tồn kho!");
            } else {
                session.setAttribute("hdError", "Không thể hủy Hóa đơn #" + maHD + "!");
            }
        }

        resp.sendRedirect(baseUrl);
    }
}