package filter;

import java.io.IOException;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.annotation.WebFilter;

import util.AuthUtil;

@WebFilter(urlPatterns = { "/manager/*", "/nhan-vien/*" })
public class AuthFilter implements Filter {

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {

		HttpServletRequest req = (HttpServletRequest) request;

		HttpServletResponse resp = (HttpServletResponse) response;

		// Kiem tra dang nhap
		if (!AuthUtil.isAuthenticated(req)) {

			resp.sendRedirect(req.getContextPath() + "/dang-nhap");

			return;
		}

		// Kiem tra quyen quan ly
		String path = req.getServletPath();

		if (path.startsWith("/manager/") && !AuthUtil.isManager(req)) {

			resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Ban khong co quyen truy cap!");

			return;
		}

		// Cho phep request tiep tuc
		chain.doFilter(request, response);
	}
}