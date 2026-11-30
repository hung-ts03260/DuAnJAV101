
package controller;

import java.io.IOException;
import java.math.BigDecimal;

import dao.SanPhamDAO;
import dao.DanhMucDAO;
import entity.SanPham;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/manager/san-pham")
public class SanPhamServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private DanhMucDAO danhMucDAO = new DanhMucDAO();

    // HIEN THI DANH SACH SAN PHAM
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Lay ma san pham can sua
        int id = 0;

        try {
            if (request.getParameter("id") != null) {
                id = Integer.parseInt(request.getParameter("id"));
            }
        } catch (NumberFormatException e) {
            id = 0;
        }

        // Neu co id thi lay san pham de sua
        if (id > 0) {
            SanPham sp = sanPhamDAO.findById(id);
            request.setAttribute("editSP", sp);
        }

        // Lay danh sach san pham
        request.setAttribute("list", sanPhamDAO.findAll());

        // Lay danh sach danh muc
        request.setAttribute("danhMucList", danhMucDAO.findAll());

        // Chuyen den trang JSP
        request.getRequestDispatcher(
                "/WEB-INF/views/sanpham/list.jsp"
        ).forward(request, response);
    }

    // THEM - SUA - XOA SAN PHAM
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        int result = 0;
        int maSP = 0;

        try {

            // XOA SAN PHAM
            if ("delete".equals(action)) {

                maSP = Integer.parseInt(request.getParameter("maSP"));

                result = sanPhamDAO.delete(maSP);

            }

            // THEM HOAC CAP NHAT SAN PHAM
            else if ("create".equals(action) || "update".equals(action)) {

                maSP = Integer.parseInt(request.getParameter("maSP"));

                int maDM = Integer.parseInt(request.getParameter("maDM"));

                String tenSP = request.getParameter("tenSP");

                String thuongHieu = request.getParameter("thuongHieu");

                BigDecimal giaBan = new BigDecimal(
                        request.getParameter("giaBan")
                );

                String hinhAnh = request.getParameter("hinhAnh");

                boolean trangThai = Boolean.parseBoolean(
                        request.getParameter("trangThai")
                );

                // KIEM TRA DU LIEU
                if (tenSP == null || tenSP.trim().isEmpty()
                        || thuongHieu == null || thuongHieu.trim().isEmpty()
                        || hinhAnh == null || hinhAnh.trim().isEmpty()
                        || giaBan.compareTo(BigDecimal.ZERO) < 0) {

                    throw new IllegalArgumentException(
                            "Vui long nhap day du thong tin!"
                    );
                }

                // Tao doi tuong san pham
                SanPham sp = new SanPham();

                sp.setMaDM(maDM);
                sp.setTenSP(tenSP.trim());
                sp.setThuongHieu(thuongHieu.trim());
                sp.setGiaBan(giaBan);
                sp.setHinhAnh(hinhAnh.trim());
                sp.setTrangThai(trangThai);

                // THEM
                if ("create".equals(action)) {

                    result = sanPhamDAO.create(sp);

                }

                // CAP NHAT
                else {

                    sp.setMaSP(maSP);

                    result = sanPhamDAO.update(sp);

                }

            } else {

                throw new IllegalArgumentException(
                        "Thao tac khong hop le!"
                );

            }

        } catch (Exception e) {

            e.printStackTrace();

            request.setAttribute("message",
                    "Du lieu khong hop le hoac thao tac that bai!");

        }

        // Neu thanh cong thi quay lai trang quan ly
        if (result > 0) {

            response.sendRedirect(
                    request.getContextPath() + "/manager/san-pham"
            );

            return;

        }

        // Neu that bai thi hien thi lai trang
        request.setAttribute("list", sanPhamDAO.findAll());

        request.setAttribute("danhMucList", danhMucDAO.findAll());

        request.getRequestDispatcher(
                "/WEB-INF/views/sanpham/list.jsp"
        ).forward(request, response);

    }
}
