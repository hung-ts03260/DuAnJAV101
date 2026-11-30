
package controller;

import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;

import dao.NhanVienDAO;
import entity.NhanVien;
import entity.TaiKhoan;
import util.AuthUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/manager/nhan-vien")
public class NhanVienServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private NhanVienDAO nhanVienDAO = new NhanVienDAO();

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        if (!AuthUtil.isManager(request)) {
            response.sendError(403);
            return;
        }

        // Lấy nhân viên cần sửa
        String id = request.getParameter("id");

        if (id != null && !id.isBlank()) {
            try {
                int maNV = Integer.parseInt(id);
                NhanVien editNV = nhanVienDAO.findById(maNV);

                if (editNV != null) {
                    request.setAttribute("editNV", editNV);
                } else {
                    request.setAttribute("loi",
                            "Không tìm thấy nhân viên!");
                }
            } catch (NumberFormatException e) {
                request.setAttribute("loi",
                        "Mã nhân viên không hợp lệ!");
            }
        }

        request.setAttribute(
                "danhSachNhanVien",
                nhanVienDAO.findAll()
        );

        request.getRequestDispatcher(
                "/WEB-INF/views/nhanvien/list.jsp"
        ).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        if (!AuthUtil.isManager(request)) {
            response.sendError(403);
            return;
        }

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        try {
            // NGỪNG HOẠT ĐỘNG / MỞ LẠI
            if ("disable".equals(action) || "enable".equals(action)) {

                int maNV = Integer.parseInt(
                        request.getParameter("maNV"));

                TaiKhoan currentUser = AuthUtil.getUser(request);

                // Không cho quản lý tự khóa chính mình
                if ("disable".equals(action)
                        && currentUser != null
                        && currentUser.getMaNV() == maNV) {

                    throw new IllegalArgumentException(
                            "Không thể tự khóa tài khoản đang đăng nhập!");
                }

                boolean active = "enable".equals(action);

                if (!nhanVienDAO.setActive(maNV, active)) {
                    throw new IllegalArgumentException(
                            "Không tìm thấy nhân viên!");
                }

            } else if ("create".equals(action)
                    || "update".equals(action)) {

                // THÊM / SỬA
                String hoTen = request.getParameter("hoTen").trim();
                String soDienThoai =
                        request.getParameter("soDienThoai").trim();
                String diaChi = request.getParameter("diaChi").trim();

                boolean gioiTinh = Boolean.parseBoolean(
                        request.getParameter("gioiTinh"));

                Date ngaySinh = Date.valueOf(
                        request.getParameter("ngaySinh"));

                if (hoTen.isEmpty() || diaChi.isEmpty()) {
                    throw new IllegalArgumentException(
                            "Vui lòng nhập đầy đủ thông tin!");
                }

                if (!soDienThoai.matches("0\\d{9,10}")) {
                    throw new IllegalArgumentException(
                            "Số điện thoại không hợp lệ!");
                }

                if (ngaySinh.after(new java.util.Date())) {
                    throw new IllegalArgumentException(
                            "Ngày sinh không được ở tương lai!");
                }

                NhanVien nv;

                if ("update".equals(action)) {

                    int maNV = Integer.parseInt(
                            request.getParameter("maNV"));

                    nv = nhanVienDAO.findById(maNV);

                    if (nv == null) {
                        throw new IllegalArgumentException(
                                "Không tìm thấy nhân viên cần sửa!");
                    }

                } else {
                    nv = new NhanVien();
                    nv.setTrangThai(true);
                }

                nv.setHoTen(hoTen);
                nv.setGioiTinh(gioiTinh);
                nv.setNgaySinh(ngaySinh);
                nv.setSoDienThoai(soDienThoai);
                nv.setDiaChi(diaChi);

                int result = "update".equals(action)
                        ? nhanVienDAO.update(nv)
                        : nhanVienDAO.create(nv);

                if (result <= 0) {
                    throw new IllegalArgumentException(
                            "Không thể lưu thông tin nhân viên!");
                }

            } else {
                throw new IllegalArgumentException(
                        "Thao tác không hợp lệ!");
            }

            response.sendRedirect(
                    request.getContextPath()
                    + "/manager/nhan-vien?success=1");
            return;

        } catch (IllegalArgumentException | NullPointerException e) {
            request.setAttribute("loi", e.getMessage());

        } catch (SQLException e) {
            log("Lỗi cập nhật trạng thái nhân viên", e);
            request.setAttribute("loi",
                    "Không thể cập nhật trạng thái nhân viên!");
        }

        doGet(request, response);
    }
}
