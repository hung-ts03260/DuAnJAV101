package filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import util.AuthUtil;

@WebFilter({"/manager/*", "/nhan-vien/*", "/ban-hang"})
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        if (!AuthUtil.isAuthenticated(req)) {
            resp.sendRedirect(req.getContextPath() + "/dang-nhap");
            return;
        }

        String uri = req.getRequestURI();
        String ctx = req.getContextPath();
        if (uri.startsWith(ctx + "/manager/") && !AuthUtil.isManager(req)) {
            resp.sendRedirect(req.getContextPath() + "/nhan-vien/trang-chu");
            return;
        }

        chain.doFilter(request, response);
    }
}