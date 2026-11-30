package util;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import entity.TaiKhoan;

public class AuthUtil {

	public static final String SESSION_USER = "user";

	// Luu thong tin tai khoan dang nhap
	public static void setUser(HttpServletRequest request, TaiKhoan user) {
		HttpSession session = request.getSession();
		session.setAttribute(SESSION_USER, user);
	}

	// Lay thong tin tai khoan dang nhap
	public static TaiKhoan getUser(HttpServletRequest request) {
		HttpSession session = request.getSession(false);

		if (session == null) {
			return null;
		}

		return (TaiKhoan) session.getAttribute(SESSION_USER);
	}

	// Kiem tra da dang nhap chua
	public static boolean isAuthenticated(HttpServletRequest request) {
		return getUser(request) != null;
	}

	// Kiem tra quyen quan ly
	public static boolean isManager(HttpServletRequest request) {
		TaiKhoan u = getUser(request);
		return u != null && u.isTrangThai() && "QUAN_LY".equalsIgnoreCase(u.getVaiTro());
	}

	// Xoa thong tin dang nhap
	public static void clear(HttpServletRequest request) {
		HttpSession session = request.getSession(false);

		if (session != null) {
			session.removeAttribute(SESSION_USER);
		}
	}
}