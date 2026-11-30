package controller;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import util.AuthUtil;

@WebServlet({"/manager/trang-chu", "/nhan-vien/trang-chu"})
public class HomeServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String path = request.getServletPath();

        if (path.startsWith("/manager/")) {

            request.getRequestDispatcher(
                    "/WEB-INF/views/home/manager.jsp")
                    .forward(request, response);

        } else {

            request.getRequestDispatcher(
                    "/WEB-INF/views/home/employee.jsp")
                    .forward(request, response);
        }
    }
}
