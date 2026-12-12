package controller;

import dao.DanhMucDAO;
import dao.KichCoDAO;
import dao.SanPhamDAO;
import dao.SanPhamKichCoDAO;
import entity.KichCo;
import entity.SanPham;
import entity.SanPhamKichCo;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.math.BigDecimal;
import java.nio.file.Paths;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import util.AuthUtil;
import util.ParamUtil;

@WebServlet("/manager/san-pham")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 1024 * 1024 * 10,
    maxRequestSize = 1024 * 1024 * 20
)
public class SanPhamServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final DanhMucDAO danhMucDAO = new DanhMucDAO();
    private final KichCoDAO kichCoDAO = new KichCoDAO();
    private final SanPhamKichCoDAO spkcDAO = new SanPhamKichCoDAO();

    private String saveUploadedImage(HttpServletRequest req, String maSP, String fallbackImage) {
        try {
            Part part = req.getPart("hinhAnh");
            if (part != null && part.getSize() > 0 && part.getSubmittedFileName() != null
                    && !part.getSubmittedFileName().trim().isEmpty()) {
                String submitted = Paths.get(part.getSubmittedFileName()).getFileName().toString();
                String ext = "";
                int dot = submitted.lastIndexOf('.');
                if (dot >= 0) ext = submitted.substring(dot);
                String fileName = maSP + "_" + System.currentTimeMillis() + ext;

                String uploadDir = req.getServletContext().getRealPath("/images/products");
                File dir = new File(uploadDir);
                if (!dir.exists()) dir.mkdirs();

                part.write(uploadDir + File.separator + fileName);
                return "images/products/" + fileName;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return fallbackImage != null ? fallbackImage : "";
    }

    private void saveStockForProduct(HttpServletRequest req, String maSP, List<KichCo> kichCoList) {
        if (kichCoList == null) return;
        for (KichCo kc : kichCoList) {
            String raw = req.getParameter("qty_" + kc.getMaKichCo());
            if (raw != null && !raw.trim().isEmpty()) {
                try {
                    int qty = Integer.parseInt(raw.trim());
                    if (qty < 0) qty = 0;
                    spkcDAO.upsertSoLuong(maSP, kc.getMaKichCo(), qty);
                } catch (NumberFormatException ignored) {}
            }
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!AuthUtil.isAuthenticated(req) || !AuthUtil.isManager(req)) {
            resp.sendRedirect(req.getContextPath() + "/dang-nhap");
            return;
        }

        String action = ParamUtil.getString(req, "action", "");
        String editId = ParamUtil.getString(req, "id", "");
        if (editId.isEmpty()) editId = ParamUtil.getString(req, "maSP", "");

        if ("edit".equals(action) && !editId.isEmpty()) {
            SanPham editSP = sanPhamDAO.findById(editId);
            if (editSP != null) {
                req.setAttribute("editSP", editSP);
                Map<Integer, Integer> editStockMap = new HashMap<>();
                for (SanPhamKichCo item : spkcDAO.findByMaSP(editId)) {
                    editStockMap.put(item.getMaKichCo(), item.getSoLuongTon());
                }
                req.setAttribute("editStockMap", editStockMap);
            }
        }

        String keyword = ParamUtil.getString(req, "q", "");
        if (keyword.isEmpty()) keyword = ParamUtil.getString(req, "keyword", "");
        int maDM = ParamUtil.getInt(req, "maDM", 0);

        req.setAttribute("list", sanPhamDAO.search(keyword, maDM));
        req.setAttribute("danhMucList", danhMucDAO.findAll());
        req.setAttribute("kichCoList", kichCoDAO.findAll());
        req.setAttribute("mapTonKho", spkcDAO.getMapAllBySanPham());
        req.setAttribute("keyword", keyword);
        req.setAttribute("selectedDM", maDM);

        req.getRequestDispatcher("/WEB-INF/views/sanpham/list.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        if (!AuthUtil.isAuthenticated(req) || !AuthUtil.isManager(req)) {
            resp.sendRedirect(req.getContextPath() + "/dang-nhap");
            return;
        }

        HttpSession session = req.getSession();
        String action = ParamUtil.getString(req, "action", "add");
        List<KichCo> kichCoList = kichCoDAO.findAll();

        if ("delete".equals(action)) {
            String maSP = ParamUtil.getString(req, "maSP", "");
            if (!maSP.isEmpty() && sanPhamDAO.delete(maSP) > 0) {
                session.setAttribute("spSuccess", "Đã xóa/ngừng kinh doanh mẫu giày " + maSP + "!");
            } else {
                session.setAttribute("spError", "Không thể xóa mẫu giày " + maSP + "!");
            }
            resp.sendRedirect(req.getContextPath() + "/manager/san-pham");
            return;
        }

        String maSP = ParamUtil.getString(req, "maSP", "").trim();
        String tenSP = ParamUtil.getString(req, "tenSP", "").trim();
        double giaBan = ParamUtil.getDouble(req, "giaBan", 0);
        int maDM = ParamUtil.getInt(req, "maDM", 0);
        boolean trangThai = ParamUtil.getInt(req, "trangThai", 1) == 1;
        String thuongHieu = ParamUtil.getString(req, "thuongHieu", "").trim();

        if (maSP.isEmpty() || tenSP.isEmpty() || giaBan <= 0) {
            session.setAttribute("spError", "Vui lòng nhập đầy đủ Mã giày, Tên mẫu giày và Giá bán hợp lệ!");
            resp.sendRedirect(req.getContextPath() + "/manager/san-pham");
            return;
        }

        if ("update".equals(action)) {
            SanPham existing = sanPhamDAO.findById(maSP);
            if (existing == null) {
                session.setAttribute("spError", "Không tìm thấy mẫu giày " + maSP + " để cập nhật!");
                resp.sendRedirect(req.getContextPath() + "/manager/san-pham");
                return;
            }
            existing.setTenSP(tenSP);
            existing.setGiaBan(BigDecimal.valueOf(giaBan));
            existing.setMaDM(maDM);
            existing.setTrangThai(trangThai);
            if (!thuongHieu.isEmpty()) existing.setThuongHieu(thuongHieu);
            existing.setHinhAnh(saveUploadedImage(req, maSP, existing.getHinhAnh()));

            if (sanPhamDAO.update(existing) > 0) {
                saveStockForProduct(req, maSP, kichCoList);
                session.setAttribute("spSuccess", "Đã cập nhật mẫu giày " + maSP + " và số lượng tồn kho!");
            } else {
                session.setAttribute("spError", "Cập nhật mẫu giày thất bại!");
            }
        } else {
            if (sanPhamDAO.findById(maSP) != null) {
                session.setAttribute("spError", "Mã giày " + maSP + " đã tồn tại!");
                resp.sendRedirect(req.getContextPath() + "/manager/san-pham");
                return;
            }
            SanPham sp = new SanPham();
            sp.setMaSP(maSP);
            sp.setTenSP(tenSP);
            sp.setGiaBan(BigDecimal.valueOf(giaBan));
            sp.setMaDM(maDM);
            sp.setTrangThai(trangThai);
            sp.setThuongHieu(thuongHieu.isEmpty() ? "Sneaker" : thuongHieu);
            sp.setHinhAnh(saveUploadedImage(req, maSP, "images/products/" + maSP + ".jpg"));

            if (sanPhamDAO.create(sp) > 0) {
                saveStockForProduct(req, maSP, kichCoList);
                session.setAttribute("spSuccess", "Đã thêm mẫu giày mới " + maSP + " kèm số lượng tồn kho!");
            } else {
                session.setAttribute("spError", "Thêm mẫu giày mới thất bại!");
            }
        }

        resp.sendRedirect(req.getContextPath() + "/manager/san-pham");
    }
}