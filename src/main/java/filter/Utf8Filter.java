package filter;

import java.io.IOException;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;

@WebFilter("/*")
public class Utf8Filter implements Filter {

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {

		// Thiết lập UTF-8 cho dữ liệu gửi lên
		request.setCharacterEncoding("UTF-8");

		// Thiết lập UTF-8 cho dữ liệu trả về
		response.setCharacterEncoding("UTF-8");

		// Cho phép request đi tiếp đến Servlet
		chain.doFilter(request, response);
	}
}
