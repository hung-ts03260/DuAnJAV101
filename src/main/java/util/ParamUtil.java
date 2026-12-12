package util;

import jakarta.servlet.http.HttpServletRequest;

public class ParamUtil {

    public static String getString(HttpServletRequest request, String name) {
        String value = request.getParameter(name);
        return value != null ? value.trim() : null;
    }

    public static String getString(HttpServletRequest request, String name, String defaultValue) {
        String value = request.getParameter(name);
        return (value != null && !value.isBlank()) ? value.trim() : defaultValue;
    }

    public static int getInt(HttpServletRequest request, String name) {
        return getInt(request, name, 0);
    }

    public static int getInt(HttpServletRequest request, String name, int defaultValue) {
        try {
            String value = request.getParameter(name);
            return (value != null && !value.isBlank()) ? Integer.parseInt(value.trim()) : defaultValue;
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    public static Integer getInteger(HttpServletRequest request, String name) {
        try {
            String value = request.getParameter(name);
            return (value != null && !value.isBlank()) ? Integer.parseInt(value.trim()) : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    public static double getDouble(HttpServletRequest request, String name) {
        return getDouble(request, name, 0.0);
    }

    public static double getDouble(HttpServletRequest request, String name, double defaultValue) {
        try {
            String value = request.getParameter(name);
            return (value != null && !value.isBlank()) ? Double.parseDouble(value.trim()) : defaultValue;
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }

    public static boolean getBoolean(HttpServletRequest request, String name) {
        return getBoolean(request, name, false);
    }

    public static boolean getBoolean(HttpServletRequest request, String name, boolean defaultValue) {
        String value = request.getParameter(name);
        return (value != null && !value.isBlank()) ? Boolean.parseBoolean(value.trim()) : defaultValue;
    }
}