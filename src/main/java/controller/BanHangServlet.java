package controller;

import dao.BanHangDAO;
import dao.DanhMucDAO;
import dao.SanPhamDAO;
import dao.SanPhamKichCoDAO;
import entity.CartItem;
import entity.SanPham;
import entity.SanPhamKichCo;
import entity.TaiKhoan;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import util.AuthUtil;
import util.ParamUtil;

@WebServlet({"/ban-hang", "/nhan-vien/ban-hang", "/manager/ban-hang"})
public class BanHangServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private final SanPhamDAO sanPhamDAO = new SanPhamDAO();
    private final DanhMucDAO danhMucDAO = new DanhMucDAO();
    private final SanPhamKichCoDAO spkcDAO = new SanPhamKichCoDAO();
    private final BanHangDAO banHangDAO = new BanHangDAO();

    @SuppressWarnings("unchecked")
    private List<CartItem> getCart(HttpSession session) {
        Object obj = session.getAttribute("POS_CART");
        if (obj instanceof List) return (List<CartItem>) obj;
        List<CartItem> cart = new ArrayList<>();
        session.setAttribute("POS_CART", cart);
        return cart;
    }

    private TaiKhoan resolveUser(HttpServletRequest req) {
        HttpSession session = req.getSession(false);
        if (session == null) return null;
        String[] keys = {"user", "taiKhoan", "account", "currentUser", "loggedInUser"};
        for (String k : keys) {
            Object obj = session.getAttribute(k);
            if (obj instanceof TaiKhoan) return (TaiKhoan) obj;
        }
        return null;
    }

    private String getRedirectTarget(HttpServletRequest req) {
        String from = ParamUtil.getString(req, "from", "");
        if ("home".equals(from)) {
            return req.getContextPath() + (AuthUtil.isManager(req) ? "/manager/trang-chu" : "/nhan-vien/trang-chu");
        }
        return req.getContextPath() + "/ban-hang";
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!AuthUtil.isAuthenticated(req)) {
            resp.sendRedirect(req.getContextPath() + "/dang-nhap");
            return;
        }

        HttpSession session = req.getSession();
        List<CartItem> cart = getCart(session);
        double tongTien = 0;
        for (CartItem item : cart) {
            tongTien += item.getThanhTien();
        }

        String keyword = ParamUtil.getString(req, "q", "");
        int maDM = ParamUtil.getInt(req, "maDM", 0);

        List<SanPham> dsSanPham = sanPhamDAO.search(keyword, maDM);
        Map<String, List<SanPhamKichCo>> mapVariants = new HashMap<>();
        for (SanPhamKichCo v : spkcDAO.findAllAvailable()) {
            mapVariants.computeIfAbsent(v.getMaSP(), k -> new ArrayList<>()).add(v);
        }

        req.setAttribute("isManager", AuthUtil.isManager(req));
        req.setAttribute("dsSanPham", dsSanPham);
        req.setAttribute("danhMucList", danhMucDAO.findAll());
        req.setAttribute("mapVariants", mapVariants);
        req.setAttribute("keyword", keyword);
        req.setAttribute("selectedDM", maDM);
        req.setAttribute("cart", cart);
        req.setAttribute("tongTien", tongTien);

        req.getRequestDispatcher("/WEB-INF/views/banhang/index.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        if (!AuthUtil.isAuthenticated(req)) {
            resp.sendRedirect(req.getContextPath() + "/dang-nhap");
            return;
        }

        HttpSession session = req.getSession();
        List<CartItem> cart = getCart(session);
        String action = ParamUtil.getString(req, "action", "");
        String targetUrl = getRedirectTarget(req);

        if ("add".equals(action)) {
            int maSPKC = ParamUtil.getInt(req, "maSPKC", 0);
            int soLuong = ParamUtil.getInt(req, "soLuong", 1);

            if (maSPKC <= 0) {
                session.setAttribute("posError", "Vui lòng chọn kích cỡ giày!");
                resp.sendRedirect(targetUrl);
                return;
            }
            if (soLuong <= 0) {
                session.setAttribute("posError", "Số lượng mua phải lớn hơn 0!");
                resp.sendRedirect(targetUrl);
                return;
            }

            SanPhamKichCo variant = spkcDAO.findById(maSPKC);
            if (variant == null || variant.getSoLuongTon() <= 0) {
                session.setAttribute("posError", "Sản phẩm kích cỡ này đã hết hàng!");
                resp.sendRedirect(targetUrl);
                return;
            }

            CartItem existing = null;
            for (CartItem item : cart) {
                if (item.getMaSPKC() == maSPKC) {
                    existing = item;
                    break;
                }
            }

            int tongSauKhiThem = soLuong + (existing != null ? existing.getSoLuong() : 0);
            if (tongSauKhiThem > variant.getSoLuongTon()) {
                session.setAttribute("posError",
                        "Số lượng mua vượt quá tồn kho hiện tại (Còn: " + variant.getSoLuongTon() + ")!");
                resp.sendRedirect(targetUrl);
                return;
            }

            if (existing != null) {
                existing.setSoLuong(tongSauKhiThem);
                existing.setSoLuongTon(variant.getSoLuongTon());
            } else {
                cart.add(new CartItem(
                        variant.getMaSPKC(),
                        variant.getMaSP(),
                        variant.getTenSP(),
                        variant.getTenKichCo(),
                        variant.getGiaBan(),
                        soLuong,
                        variant.getSoLuongTon()
                ));
            }
            session.setAttribute("posSuccess",
                    "Đã thêm " + variant.getTenSP() + " (Size " + variant.getTenKichCo() + " x" + soLuong + ") vào giỏ!");

        } else if ("remove".equals(action)) {
            int maSPKC = ParamUtil.getInt(req, "maSPKC", 0);
            Iterator<CartItem> it = cart.iterator();
            while (it.hasNext()) {
                if (it.next().getMaSPKC() == maSPKC) {
                    it.remove();
                    break;
                }
            }

        } else if ("clear".equals(action)) {
            cart.clear();

        } else if ("checkout".equals(action)) {
            if (cart.isEmpty()) {
                session.setAttribute("posError", "Giỏ hàng đang trống, vui lòng chọn sản phẩm trước khi thanh toán!");
                resp.sendRedirect(req.getContextPath() + "/ban-hang");
                return;
            }

            double tongTien = 0;
            for (CartItem item : cart) {
                tongTien += item.getThanhTien();
            }

            String phuongThucTT = ParamUtil.getString(req, "phuongThucTT", "Tiền mặt");
            double tienKhachDua = ParamUtil.getDouble(req, "tienKhachDua", 0);

            if ("Chuyển khoản".equals(phuongThucTT)) {
                tienKhachDua = tongTien;
            }

            if (tienKhachDua < tongTien) {
                session.setAttribute("posError", "Số tiền khách đưa nhỏ hơn tổng tiền hóa đơn!");
                resp.sendRedirect(req.getContextPath() + "/ban-hang");
                return;
            }

            double tienThua = tienKhachDua - tongTien;
            TaiKhoan user = resolveUser(req);
            int maNV = (user != null && user.getMaNV() > 0) ? user.getMaNV() : 1;

            int maHD = banHangDAO.thanhToan(maNV, tongTien, tienKhachDua, tienThua, phuongThucTT, cart);
            if (maHD > 0) {
                cart.clear();
                session.setAttribute("posSuccess",
                        "Thanh toán thành công Hóa đơn #" + maHD + " (" + phuongThucTT + ")!");
            } else if (maHD == -1) {
                session.setAttribute("posError", "Giao dịch bị hủy do một sản phẩm trong giỏ vừa hết tồn kho!");
            } else {
                session.setAttribute("posError", "Lỗi hệ thống khi lưu hóa đơn, giao dịch đã được hoàn tác!");
            }
        }

        resp.sendRedirect(targetUrl);
    }
}