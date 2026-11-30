
package controller;

import java.io.IOException;
import java.sql.Date;

import dao.DanhMucDAO;
import entity.DanhMuc;
import util.ParamUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/manager/danh-muc")
public class DanhMucServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	private DanhMucDAO danhMucDAO = new DanhMucDAO();

	// Hien thi danh sach va form sua
	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		int id = ParamUtil.getInt(request, "id");

		if (id > 0) {
			DanhMuc dm = danhMucDAO.findById(id);
			request.setAttribute("editDM", dm);
		}

		request.setAttribute("list", danhMucDAO.findAll());

		request.getRequestDispatcher("/WEB-INF/views/danhmuc/list.jsp").forward(request, response);
	}

	// Xu ly them, sua, xoa
	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		String action = ParamUtil.getString(request, "action");
		int maDM = ParamUtil.getInt(request, "maDM");

		int result = 0;
		String message = "Thao tác thất bại!";

		if ("delete".equals(action)) {

			if (maDM > 0) {
				result = danhMucDAO.delete(maDM);
			}

			message = "Không thể xóa danh mục. " + "Danh mục có thể đang chứa sản phẩm.";

		} else if ("create".equals(action) || "update".equals(action)) {

			String tenDM = ParamUtil.getString(request, "tenDM");
			String moTa = ParamUtil.getString(request, "moTa");
			boolean trangThai = ParamUtil.getBoolean(request, "trangThai");

			if (tenDM == null || tenDM.trim().isEmpty()) {
				message = "Vui lòng nhập tên danh mục!";
			} else {

				DanhMuc dm;

				if ("update".equals(action)) {

					dm = maDM > 0 ? danhMucDAO.findById(maDM) : null;

					if (dm != null) {
						dm.setTenDM(tenDM.trim());
						dm.setMoTa(moTa);
						dm.setTrangThai(trangThai);

						result = danhMucDAO.update(dm);
					} else {
						message = "Không tìm thấy danh mục cần sửa!";
					}

				} else {

					dm = new DanhMuc();
					dm.setTenDM(tenDM.trim());
					dm.setMoTa(moTa);
					dm.setTrangThai(trangThai);
					dm.setNgayTao(new Date(System.currentTimeMillis()));

					result = danhMucDAO.create(dm);
				}
			}
		} else {
			message = "Thao tác không hợp lệ!";
		}

		if (result > 0) {
			response.sendRedirect(request.getContextPath() + "/manager/danh-muc");
			return;
		}

		// Hien thi lai form khi co loi
		if ("update".equals(action) && maDM > 0) {
			request.setAttribute("editDM", danhMucDAO.findById(maDM));
		}

		request.setAttribute("message", message);
		request.setAttribute("list", danhMucDAO.findAll());

		request.getRequestDispatcher("/WEB-INF/views/danhmuc/list.jsp").forward(request, response);
	}
}
