package util;

import java.text.SimpleDateFormat;
import java.util.Date;

import jakarta.servlet.http.HttpServletRequest;

public class ParamUtil {

	// Tra ve gia tri kieu String
	public static String getString(HttpServletRequest request, String name) {
		try {
			return request.getParameter(name);
		} catch (Exception e) {
			return null;
		}
	}

	// Tra ve gia tri kieu int
	public static int getInt(HttpServletRequest request, String name) {
		try {
			return Integer.parseInt(request.getParameter(name));
		} catch (Exception e) {
			return 0;
		}
	}

	// Tra ve gia tri kieu Date
	public static Date getDate(HttpServletRequest request, String name, String pattern) {
		try {
			String value = request.getParameter(name);
			SimpleDateFormat sdf = new SimpleDateFormat(pattern);
			sdf.setLenient(false);
			return sdf.parse(value);
		} catch (Exception e) {
			return null;
		}
	}

	// Tra ve gia tri kieu boolean
	public static boolean getBoolean(HttpServletRequest request, String name) {
		String value = request.getParameter(name);

		return "true".equalsIgnoreCase(value) || "1".equals(value) || "on".equalsIgnoreCase(value);
	}
}
