<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.text.*, entity.*" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<%
    String ctx = request.getContextPath();
    boolean isManager = Boolean.TRUE.equals(request.getAttribute("isManager"));
    String homeUrl = ctx + (isManager ? "/manager/trang-chu" : "/nhan-vien/trang-chu");
    String hdUrl = ctx + (isManager ? "/manager/hoa-don" : "/nhan-vien/hoa-don");
    NumberFormat nf = NumberFormat.getInstance(Locale.forLanguageTag("vi-VN"));

    @SuppressWarnings("unchecked")
    List<SanPham> dsSanPham = (List<SanPham>) request.getAttribute("dsSanPham");
    if (dsSanPham == null) dsSanPham = new ArrayList<>();

    @SuppressWarnings("unchecked")
    List<DanhMuc> danhMucList = (List<DanhMuc>) request.getAttribute("danhMucList");
    if (danhMucList == null) danhMucList = new ArrayList<>();

    @SuppressWarnings("unchecked")
    Map<String, List<SanPhamKichCo>> mapVariants = (Map<String, List<SanPhamKichCo>>) request.getAttribute("mapVariants");
    if (mapVariants == null) mapVariants = new HashMap<>();

    @SuppressWarnings("unchecked")
    List<CartItem> cart = (List<CartItem>) request.getAttribute("cart");
    if (cart == null) cart = new ArrayList<>();
    double tongTien = request.getAttribute("tongTien") != null ? (Double) request.getAttribute("tongTien") : 0;

    String keyword = request.getAttribute("keyword") != null ? request.getAttribute("keyword").toString() : "";
    int selectedDM = request.getAttribute("selectedDM") != null ? (Integer) request.getAttribute("selectedDM") : 0;

    String posError = (String) session.getAttribute("posError");
    String posSuccess = (String) session.getAttribute("posSuccess");
    if (posError != null) session.removeAttribute("posError");
    if (posSuccess != null) session.removeAttribute("posSuccess");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Anh Em Cây Khế - Bán Hàng Tại Quầy</title>
    <style>
        * { box-sizing: border-box; }
        body { font-family: 'Segoe UI', Arial, sans-serif; margin: 0; background: #f0f2f5; color: #1e293b; }
        .topbar {
            background: #162d50; color: #fff; padding: 0 32px; height: 58px;
            display: flex; justify-content: space-between; align-items: center;
        }
        .topbar .brand { font-weight: 700; font-size: 16px; }
        .topbar .nav-links { display: flex; gap: 6px; }
        .topbar .nav-links a { color: #cbd5e1; text-decoration: none; padding: 8px 14px; border-radius: 6px; font-size: 14px; }
        .topbar .nav-links a.active { background: #0d6efd; color: #fff; font-weight: 600; }

        .container { max-width: 1380px; margin: 22px auto; padding: 0 20px 40px; }
        .pos-grid { display: grid; grid-template-columns: 1.45fr 1fr; gap: 22px; align-items: start; }
        .right-col { display: flex; flex-direction: column; gap: 20px; }
        .card { background: #fff; border-radius: 12px; padding: 20px; box-shadow: 0 2px 8px rgba(15,23,42,0.06); border: 1px solid #e2e8f0; }
        h3 { margin: 0; color: #162d50; font-size: 17px; }

        .alert-err { background: #fef2f2; border: 1px solid #fecaca; color: #b91c1c; padding: 11px 14px; border-radius: 8px; margin-bottom: 16px; font-weight: 600; }
        .alert-ok  { background: #ecfdf5; border: 1px solid #a7f3d0; color: #065f46; padding: 11px 14px; border-radius: 8px; margin-bottom: 16px; font-weight: 600; }

        /* Menu chọn sản phẩm bên trái */
        .filter-bar { display: flex; gap: 8px; margin: 14px 0 16px; flex-wrap: wrap; }
        .filter-bar input { flex: 1; min-width: 180px; padding: 8px 11px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 13.5px; }
        .filter-bar select { padding: 8px 10px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 13.5px; background: #fff; }

        .product-menu-grid {
            display: grid; grid-template-columns: repeat(auto-fill, minmax(215px, 1fr));
            gap: 14px; max-height: 760px; overflow-y: auto; padding-right: 4px;
        }
        .p-item {
            border: 1px solid #e2e8f0; border-radius: 10px; background: #fff;
            display: flex; flex-direction: column; overflow: hidden; transition: box-shadow 0.15s;
        }
        .p-item:hover { box-shadow: 0 4px 12px rgba(15,23,42,0.08); }
        .p-item img { width: 100%; height: 130px; object-fit: contain; background: #f8fafc; padding: 10px; }
        .p-body { padding: 12px; display: flex; flex-direction: column; flex: 1; }
        .p-code { font-size: 11.5px; color: #64748b; font-weight: 600; }
        .p-name { font-size: 13.5px; font-weight: 700; color: #0f172a; margin: 2px 0 6px; line-height: 1.3; }
        .p-price { font-size: 15px; font-weight: 800; color: #dc2626; margin-bottom: 10px; }

        .p-form { margin-top: auto; display: flex; flex-direction: column; gap: 6px; }
        .p-row { display: flex; gap: 5px; }
        .p-row select { flex: 1; padding: 6px; border: 1px solid #cbd5e1; border-radius: 5px; font-size: 12.5px; background: #fff; }
        .p-row input[type="number"] { width: 52px; padding: 6px 4px; border: 1px solid #cbd5e1; border-radius: 5px; font-size: 12.5px; text-align: center; }
        .btn-add {
            width: 100%; padding: 7px; background: #0d6efd; color: #fff; border: none;
            border-radius: 5px; font-weight: 600; font-size: 13px; cursor: pointer;
        }
        .btn-add:hover { background: #0b5ed7; }
        .out-badge {
            margin-top: auto; text-align: center; padding: 7px; background: #f1f5f9;
            color: #64748b; border-radius: 5px; font-size: 12.5px; font-weight: 600;
        }

        /* Giỏ hàng & Thanh toán bên phải */
        .cart-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px; gap: 10px; }
        table { width: 100%; border-collapse: collapse; font-size: 13px; }
        th { background: #f8fafc; color: #475569; padding: 9px 6px; border-bottom: 2px solid #e2e8f0; text-align: left; }
        td { padding: 9px 6px; border-bottom: 1px solid #f1f5f9; }

        .btn { padding: 8px 14px; border: none; border-radius: 6px; font-weight: 600; cursor: pointer; font-size: 13.5px; text-decoration: none; display: inline-block; }
        .btn-dark { background: #162d50; color: #fff; }
        .btn-gray { background: #e2e8f0; color: #334155; }
        .btn-exact { background: #162d50; color: #fff; white-space: nowrap; padding: 10px 14px; }
        .btn-exact:hover { background: #0d6efd; }
        .btn-green { background: #059669; color: #fff; width: 100%; padding: 12px; font-size: 15px; }
        .btn-red { background: #fee2e2; color: #dc2626; padding: 4px 8px; font-size: 12px; }

        .pay-box label { display: block; font-weight: 600; margin: 12px 0 6px; font-size: 13.5px; }
        .cash-row { display: flex; gap: 8px; align-items: center; }
        .cash-row input[type="number"] { flex: 1; padding: 10px 12px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 15px; font-weight: 700; }
        .qr-panel { display: none; background: #eff6ff; border: 1px solid #93c5fd; border-radius: 10px; padding: 12px; margin-top: 10px; text-align: center; }

        @media (max-width: 1024px) { .pos-grid { grid-template-columns: 1fr; } }
    </style>
</head>
<body>

<div class="topbar">
    <div class="brand">Anh Em Cây Khế - BÁN HÀNG TẠI QUẦY</div>
    <nav class="nav-links">
        <a href="<%=homeUrl%>">Trang chủ</a>
        <a href="<%=ctx%>/ban-hang" class="active">Bán hàng</a>
        <a href="<%=hdUrl%>"><%= isManager ? "Hóa đơn" : "Hóa đơn của tôi" %></a>
        <% if (isManager) { %>
            <a href="<%=ctx%>/manager/san-pham">Sản phẩm</a>
            <a href="<%=ctx%>/manager/thong-ke">Thống kê</a>
        <% } %>
        <a href="<%=ctx%>/dang-xuat">Đăng xuất</a>
    </nav>
</div>

<div class="container">
    <% if (posError != null) { %><div class="alert-err"><%=esc(posError)%></div><% } %>
    <% if (posSuccess != null) { %><div class="alert-ok"><%=esc(posSuccess)%></div><% } %>

    <div class="pos-grid">
        <!-- CỘT TRÁI: MENU THÊM SẢN PHẨM -->
        <div class="card">
            <h3>1. Menu Chọn Sản Phẩm (<%=dsSanPham.size()%> mẫu)</h3>
            <form class="filter-bar" method="get" action="<%=ctx%>/ban-hang">
                <input type="text" name="q" value="<%=esc(keyword)%>" placeholder="Tìm tên giày, mã giày...">
                <select name="maDM">
                    <option value="0">Tất cả danh mục</option>
                    <% for (DanhMuc dm : danhMucList) { %>
                        <option value="<%=dm.getMaDM()%>" <%= selectedDM == dm.getMaDM() ? "selected" : "" %>>
                            <%=esc(dm.getTenDM())%>
                        </option>
                    <% } %>
                </select>
                <button type="submit" class="btn btn-dark">Tìm</button>
                <a href="<%=ctx%>/ban-hang" class="btn btn-gray">Tất cả</a>
            </form>

            <% if (!dsSanPham.isEmpty()) { %>
                <div class="product-menu-grid">
                    <% for (SanPham sp : dsSanPham) {
                        if (!sp.isTrangThai()) continue;
                        String hinh = sp.getHinhAnh() != null ? sp.getHinhAnh() : "";
                        if (hinh.startsWith("/")) hinh = hinh.substring(1);
                        List<SanPhamKichCo> variants = mapVariants.get(sp.getMaSP());
                    %>
                        <div class="p-item">
                            <% if (!hinh.isEmpty()) { %>
                                <img src="<%=ctx + "/" + esc(hinh)%>" alt="<%=esc(sp.getTenSP())%>">
                            <% } %>
                            <div class="p-body">
                                <div class="p-code">Mã: <%=esc(sp.getMaSP())%></div>
                                <div class="p-name"><%=esc(sp.getTenSP())%></div>
                                <div class="p-price"><%=nf.format(sp.getGiaBan())%> đ</div>

                                <% if (variants != null && !variants.isEmpty()) { %>
                                    <form class="p-form" method="post" action="<%=ctx%>/ban-hang">
                                        <input type="hidden" name="action" value="add">
                                        <div class="p-row">
                                            <select name="maSPKC" required>
                                                <% for (SanPhamKichCo v : variants) { %>
                                                    <option value="<%=v.getMaSPKC()%>">Size <%=esc(v.getTenKichCo())%> (Còn <%=v.getSoLuongTon()%>)</option>
                                                <% } %>
                                            </select>
                                            <input type="number" name="soLuong" value="1" min="1" required title="Số lượng">
                                        </div>
                                        <button type="submit" class="btn-add">+ Thêm vào giỏ</button>
                                    </form>
                                <% } else { %>
                                    <div class="out-badge">Tạm hết hàng</div>
                                <% } %>
                            </div>
                        </div>
                    <% } %>
                </div>
            <% } else { %>
                <div style="text-align:center; padding:30px; color:#64748b;">Không tìm thấy sản phẩm phù hợp.</div>
            <% } %>
        </div>

        <!-- CỘT PHẢI: GIỎ HÀNG Ở TRÊN + THANH TOÁN Ở DƯỚI -->
        <div class="right-col">
            <!-- GIỎ HÀNG -->
            <div class="card">
                <div class="cart-header">
                    <h3>2. Giỏ Hàng Hóa Đơn (<%=cart.size()%> loại)</h3>
                    <% if (!cart.isEmpty()) { %>
                        <form method="post" action="<%=ctx%>/ban-hang" style="margin:0;">
                            <input type="hidden" name="action" value="clear">
                            <button type="submit" class="btn btn-red" style="padding:5px 10px;">Xóa hết</button>
                        </form>
                    <% } %>
                </div>

                <table>
                    <thead>
                    <tr>
                        <th>Mẫu giày</th>
                        <th>Size</th>
                        <th>Đơn giá</th>
                        <th>SL</th>
                        <th>Thành tiền</th>
                        <th></th>
                    </tr>
                    </thead>
                    <tbody>
                    <% if (!cart.isEmpty()) {
                        for (CartItem item : cart) {
                    %>
                        <tr>
                            <td><strong><%=esc(item.getTenSP())%></strong><br><small style="color:#64748b;"><%=esc(item.getMaSP())%></small></td>
                            <td><%=esc(item.getTenKichCo())%></td>
                            <td><%=nf.format(item.getDonGia())%> đ</td>
                            <td><%=item.getSoLuong()%></td>
                            <td style="font-weight:700; color:#0f172a;"><%=nf.format(item.getThanhTien())%> đ</td>
                            <td>
                                <form method="post" action="<%=ctx%>/ban-hang" style="margin:0;">
                                    <input type="hidden" name="action" value="remove">
                                    <input type="hidden" name="maSPKC" value="<%=item.getMaSPKC()%>">
                                    <button type="submit" class="btn btn-red">Xóa</button>
                                </form>
                            </td>
                        </tr>
                    <%  }
                    } else { %>
                        <tr>
                            <td colspan="6" style="text-align:center; padding:22px; color:#64748b;">
                                Giỏ hàng đang trống. Hãy chọn giày ở menu bên trái.
                            </td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>

            <!-- THANH TOÁN -->
            <div class="card pay-box">
                <h3 style="margin-bottom:12px;">3. Thanh Toán Hóa Đơn</h3>
                <div style="background:#f8fafc; padding:12px 15px; border-radius:8px; display:flex; justify-content:space-between; align-items:center;">
                    <span style="font-weight:600; color:#475569;">Tổng tiền thanh toán:</span>
                    <span style="font-size:23px; font-weight:800; color:#d63384;"><%=nf.format(tongTien)%> đ</span>
                </div>

                <form method="post" action="<%=ctx%>/ban-hang">
                    <input type="hidden" name="action" value="checkout">
                    <input type="hidden" id="tongTienVal" value="<%=(long) tongTien%>">

                    <label>Phương thức thanh toán:</label>
                    <div style="display:flex; gap:18px; margin-bottom:6px;">
                        <label style="margin:0; font-weight:500; cursor:pointer;">
                            <input type="radio" name="phuongThucTT" value="Tiền mặt" checked onchange="switchPayment(this.value)"> Tiền mặt
                        </label>
                        <label style="margin:0; font-weight:500; cursor:pointer;">
                            <input type="radio" name="phuongThucTT" value="Chuyển khoản" onchange="switchPayment(this.value)"> Chuyển khoản (QR)
                        </label>
                    </div>

                    <div id="qrPanel" class="qr-panel">
                        <div style="font-weight:700; color:#1d4ed8; margin-bottom:4px;">CHUYỂN KHOẢN NGÂN HÀNG</div>
                        <div style="font-size:13px;">MB Bank • STK: <strong>0902345678</strong> • Chủ TK: <strong>ANH EM CÂY KHẾ</strong></div>
                        <div style="font-size:12.5px; color:#475569; margin-top:4px;">Số tiền: <strong><%=nf.format(tongTien)%> đ</strong></div>
                    </div>

                    <label for="tienKhachDua">Tiền khách đưa (VNĐ):</label>
                    <div class="cash-row">
                        <input type="number" id="tienKhachDua" name="tienKhachDua" min="0" step="1000" placeholder="Nhập số tiền khách đưa..." required oninput="calcChange()">
                        <button type="button" id="btnDuTien" class="btn btn-exact" onclick="fillExactCash()">Đủ tiền</button>
                    </div>

                    <div style="margin:12px 0 16px; display:flex; justify-content:space-between; font-size:15px;">
                        <span style="font-weight:600; color:#475569;">Tiền thừa trả khách:</span>
                        <strong id="tienThuaText" style="color:#059669;">0 đ</strong>
                    </div>

                    <button type="submit" class="btn btn-green">Xác nhận thanh toán &amp; Lưu hóa đơn</button>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
    const tongTien = Number(document.getElementById('tongTienVal').value || 0);
    const inputKhachDua = document.getElementById('tienKhachDua');
    const tienThuaText = document.getElementById('tienThuaText');
    const btnDuTien = document.getElementById('btnDuTien');

    const calcChange = () => {
        const khachDua = Number(inputKhachDua.value || 0);
        const thua = khachDua - tongTien;
        tienThuaText.textContent = (thua >= 0 ? thua : 0).toLocaleString('vi-VN') + ' đ';
    };

    const fillExactCash = () => {
        inputKhachDua.value = tongTien;
        calcChange();
    };

    const switchPayment = (type) => {
        const qrPanel = document.getElementById('qrPanel');
        if (type === 'Chuyển khoản') {
            qrPanel.style.display = 'block';
            inputKhachDua.value = tongTien;
            inputKhachDua.readOnly = true;
            btnDuTien.style.display = 'none';
        } else {
            qrPanel.style.display = 'none';
            inputKhachDua.readOnly = false;
            btnDuTien.style.display = 'inline-block';
        }
        calcChange();
    };
</script>
</body>
</html>