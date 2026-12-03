package controller;

import java.io.IOException;

import dao.TaiKhoanDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import util.ParamUtil;

@WebServlet({"/quen-mat-khau", "/dat-lai-mat-khau"})
public class ForgotPasswordServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final TaiKhoanDAO taiKhoanDAO = new TaiKhoanDAO();

    private static final String RECOVERY_USERNAME = "recoveryUsername";
    private static final String RECOVERY_TIME = "recoveryTime";
    private static final long RECOVERY_VALIDITY = 5 * 60 * 1000L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String path = request.getServletPath();

        if ("/dat-lai-mat-khau".equals(path)) {
            if (!isRecoveryValid(request.getSession(false))) {
                clearRecovery(request.getSession(false));
                response.sendRedirect(request.getContextPath() + "/quen-mat-khau");
                return;
            }
            request.getRequestDispatcher("/WEB-INF/views/auth/reset-password.jsp")
                   .forward(request, response);
            return;
        }

        request.getRequestDispatcher("/WEB-INF/views/auth/forgot-password.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String path = request.getServletPath();

        if ("/quen-mat-khau".equals(path)) {
            verifyAccount(request, response);
        } else if ("/dat-lai-mat-khau".equals(path)) {
            resetPassword(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }

    private void verifyAccount(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String tenDangNhap = ParamUtil.getString(request, "tenDangNhap");
        String soDienThoai = ParamUtil.getString(request, "soDienThoai");

        if (tenDangNhap == null || tenDangNhap.isBlank()
                || soDienThoai == null || soDienThoai.isBlank()) {
            request.setAttribute("message", "Vui lòng nhập đầy đủ thông tin.");
            request.getRequestDispatcher("/WEB-INF/views/auth/forgot-password.jsp")
                   .forward(request, response);
            return;
        }

        if (taiKhoanDAO.verifyRecoveryInfo(tenDangNhap.trim(), soDienThoai.trim())) {
            HttpSession session = request.getSession();
            session.setAttribute(RECOVERY_USERNAME, tenDangNhap.trim());
            session.setAttribute(RECOVERY_TIME, System.currentTimeMillis());
            response.sendRedirect(request.getContextPath() + "/dat-lai-mat-khau");
        } else {
            request.setAttribute("message",
                    "Thông tin không chính xác hoặc tài khoản không đủ điều kiện khôi phục.");
            request.getRequestDispatcher("/WEB-INF/views/auth/forgot-password.jsp")
                   .forward(request, response);
        }
    }

    private void resetPassword(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (!isRecoveryValid(session)) {
            clearRecovery(session);
            response.sendRedirect(request.getContextPath() + "/quen-mat-khau");
            return;
        }

        String matKhauMoi = ParamUtil.getString(request, "matKhauMoi");
        String xacNhanMatKhau = ParamUtil.getString(request, "xacNhanMatKhau");

        if (matKhauMoi == null || matKhauMoi.length() < 6) {
            request.setAttribute("message", "Mật khẩu phải có ít nhất 6 ký tự.");
            request.getRequestDispatcher("/WEB-INF/views/auth/reset-password.jsp")
                   .forward(request, response);
            return;
        }

        if (!matKhauMoi.equals(xacNhanMatKhau)) {
            request.setAttribute("message", "Mật khẩu xác nhận không khớp.");
            request.getRequestDispatcher("/WEB-INF/views/auth/reset-password.jsp")
                   .forward(request, response);
            return;
        }

        String username = (String) session.getAttribute(RECOVERY_USERNAME);
        int updated = taiKhoanDAO.updatePassword(username, matKhauMoi);
        clearRecovery(session);

        if (updated > 0) {
            response.sendRedirect(request.getContextPath()
                    + "/dang-nhap?reset=success");
        } else {
            request.setAttribute("message", "Không thể cập nhật mật khẩu. Vui lòng thử lại.");
            request.getRequestDispatcher("/WEB-INF/views/auth/forgot-password.jsp")
                   .forward(request, response);
        }
    }

    private boolean isRecoveryValid(HttpSession session) {
        if (session == null) return false;
        Object username = session.getAttribute(RECOVERY_USERNAME);
        Object time = session.getAttribute(RECOVERY_TIME);
        if (!(username instanceof String) || !(time instanceof Long)) return false;
        return System.currentTimeMillis() - (Long) time <= RECOVERY_VALIDITY;
    }

    private void clearRecovery(HttpSession session) {
        if (session != null) {
            session.removeAttribute(RECOVERY_USERNAME);
            session.removeAttribute(RECOVERY_TIME);
        }
    }
}
