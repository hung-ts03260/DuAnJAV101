package controller;

import java.io.IOException;

import dao.TaiKhoanDAO;
import entity.TaiKhoan;
import util.AuthUtil;
import util.ParamUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet({"/dang-nhap", "/dang-xuat"})
public class AuthServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    TaiKhoanDAO taiKhoanDAO = new TaiKhoanDAO();

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getServletPath();

        // Xu ly dang xuat
        if (path.equals("/dang-xuat")) {
            AuthUtil.clear(request);
            response.sendRedirect(
                    request.getContextPath() + "/dang-nhap");
            return;
        }

        // Hien thi trang dang nhap
        request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String tenDangNhap =
                ParamUtil.getString(request, "tenDangNhap");

        String matKhau =
                ParamUtil.getString(request, "matKhau");

        // Tim tai khoan trong SQL Server
        TaiKhoan user =
                taiKhoanDAO.findByTenDangNhap(tenDangNhap);

        // Kiem tra ten dang nhap va mat khau
        if (user == null || matKhau == null
                || !matKhau.equals(user.getMatKhau())) {

            request.setAttribute("message",
                    "Tên đăng nhập hoặc mật khẩu không đúng!");

        } else if (!user.isTrangThai()) {

            request.setAttribute("message",
                    "Tài khoản đã bị khóa!");

        } else {

            // Dang nhap thanh cong
//            request.changeSessionId();
            AuthUtil.setUser(request, user);

            // Phan quyen
            if (AuthUtil.isManager(request)) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/manager/trang-chu");
            } else {
                response.sendRedirect(
                        request.getContextPath()
                        + "/nhan-vien/trang-chu");
            }

            return;
        }

        request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp")
               .forward(request, response);
    }
}
