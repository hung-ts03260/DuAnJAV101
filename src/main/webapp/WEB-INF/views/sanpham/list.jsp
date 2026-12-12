<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.util.ArrayList, java.util.Map, java.util.HashMap, java.text.NumberFormat, java.util.Locale, entity.SanPham, entity.DanhMuc, entity.KichCo, entity.SanPhamKichCo" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                .replace("\"", "&quot;").replace("'", "&#39;");
    }
%>
<%
    String ctx = request.getContextPath();
    NumberFormat nf = NumberFormat.getInstance(Locale.forLanguageTag("vi-VN"));

    @SuppressWarnings("unchecked")
    List<SanPham> list = (List<SanPham>) request.getAttribute("list");
    if (list == null) list = new ArrayList<>();

    @SuppressWarnings("unchecked")
    List<DanhMuc> danhMucList = (List<DanhMuc>) request.getAttribute("danhMucList");
    if (danhMucList == null) danhMucList = new ArrayList<>();

    Map<Integer, String> dmNameMap = new HashMap<>();
    for (DanhMuc dm : danhMucList) {
        dmNameMap.put(dm.getMaDM(), dm.getTenDM());
    }

    @SuppressWarnings("unchecked")
    List<KichCo> kichCoList = (List<KichCo>) request.getAttribute("kichCoList");
    if (kichCoList == null) kichCoList = new ArrayList<>();

    @SuppressWarnings("unchecked")
    Map<String, List<SanPhamKichCo>> mapTonKho = (Map<String, List<SanPhamKichCo>>) request.getAttribute("mapTonKho");
    if (mapTonKho == null) mapTonKho = new HashMap<>();

    SanPham editSP = (SanPham) request.getAttribute("editSP");
    boolean isEdit = (editSP != null);

    @SuppressWarnings("unchecked")
    Map<Integer, Integer> editStockMap = (Map<Integer, Integer>) request.getAttribute("editStockMap");
    if (editStockMap == null) editStockMap = new HashMap<>();

    String keyword = request.getAttribute("keyword") != null ? request.getAttribute("keyword").toString() : "";
    int selectedDM = request.getAttribute("selectedDM") != null ? (Integer) request.getAttribute("selectedDM") : 0;

    String spError = (String) session.getAttribute("spError");
    String spSuccess = (String) session.getAttribute("spSuccess");
    if (spError != null) session.removeAttribute("spError");
    if (spSuccess != null) session.removeAttribute("spSuccess");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Anh Em Cây Khế - Quản Lý Sản Phẩm</title>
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

        .container { max-width: 1280px; margin: 24px auto; padding: 0 20px 44px; }
        .card { background: #fff; border-radius: 12px; padding: 24px; box-shadow: 0 2px 8px rgba(15,23,42,0.06); border: 1px solid #e2e8f0; margin-bottom: 22px; }
        h3 { margin-top: 0; color: #162d50; font-size: 18px; }

        .alert-err { background: #fef2f2; border: 1px solid #fecaca; color: #b91c1c; padding: 11px 15px; border-radius: 8px; margin-bottom: 16px; font-weight: 600; }
        .alert-ok  { background: #ecfdf5; border: 1px solid #a7f3d0; color: #065f46; padding: 11px 15px; border-radius: 8px; margin-bottom: 16px; font-weight: 600; }

        .form-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; margin-bottom: 16px; }
        .form-group label { display: block; font-size: 13.5px; font-weight: 600; margin-bottom: 6px; color: #334155; }
        .form-group input, .form-group select {
            width: 100%; padding: 9px 12px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 14px; background: #fff;
        }
        .form-group input[readonly] { background: #f1f5f9; color: #64748b; }

        .stock-box {
            background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px; padding: 14px 16px; margin-bottom: 18px;
        }
        .stock-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px; flex-wrap: wrap; gap: 10px; }
        .stock-header span { font-weight: 700; font-size: 14px; color: #162d50; }
        .quick-fill { display: flex; gap: 6px; align-items: center; }
        .quick-fill input { width: 95px; padding: 6px 8px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 13px; }
        .size-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(115px, 1fr)); gap: 10px; }
        .size-item { background: #fff; border: 1px solid #cbd5e1; border-radius: 6px; padding: 8px 10px; }
        .size-item label { display: block; font-size: 12.5px; font-weight: 700; color: #475569; margin-bottom: 4px; }
        .size-item input { width: 100%; padding: 6px 8px; border: 1px solid #cbd5e1; border-radius: 5px; font-size: 13.5px; font-weight: 600; }

        .btn { padding: 9px 18px; border: none; border-radius: 6px; font-weight: 600; cursor: pointer; font-size: 13.5px; text-decoration: none; display: inline-block; }
        .btn-blue { background: #0d6efd; color: #fff; }
        .btn-dark { background: #162d50; color: #fff; }
        .btn-gray { background: #e2e8f0; color: #334155; }
        .btn-sm-edit { background: #e2e8f0; color: #1e293b; padding: 5px 10px; font-size: 12.5px; }
        .btn-sm-del  { background: #fee2e2; color: #dc2626; padding: 5px 10px; font-size: 12.5px; }

        .search-bar { display: flex; gap: 10px; margin-bottom: 18px; flex-wrap: wrap; }
        .search-bar input { flex: 1; min-width: 240px; padding: 9px 12px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 14px; }
        .search-bar select { padding: 9px 12px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 14px; }

        table { width: 100%; border-collapse: collapse; font-size: 14px; }
        th { background: #f8fafc; color: #475569; padding: 11px 10px; border-bottom: 2px solid #e2e8f0; text-align: left; }
        td { padding: 10px; border-bottom: 1px solid #f1f5f9; vertical-align: middle; }
        .thumb { width: 52px; height: 52px; object-fit: contain; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px; padding: 3px; }
        .size-tags { display: flex; flex-wrap: wrap; gap: 4px; margin-top: 4px; }
        .size-tag { background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; padding: 2px 6px; border-radius: 4px; font-size: 11.5px; font-weight: 600; }

        @media (max-width: 900px) { .form-grid { grid-template-columns: 1fr; } }
    </style>
</head>
<body>

<div class="topbar">
    <div class="brand">Anh Em Cây Khế - QUẢN LÝ SẢN PHẨM</div>
    <nav class="nav-links">
        <a href="<%=ctx%>/manager/trang-chu">Trang chủ</a>
        <a href="<%=ctx%>/ban-hang">Bán hàng</a>
        <a href="<%=ctx%>/manager/hoa-don">Hóa đơn</a>
        <a href="<%=ctx%>/manager/san-pham" class="active">Sản phẩm</a>
        <a href="<%=ctx%>/manager/thong-ke">Thống kê</a>
        <a href="<%=ctx%>/dang-xuat">Đăng xuất</a>
    </nav>
</div>

<div class="container">
    <% if (spError != null) { %><div class="alert-err"><%=esc(spError)%></div><% } %>
    <% if (spSuccess != null) { %><div class="alert-ok"><%=esc(spSuccess)%></div><% } %>

    <div class="card">
        <h3><%= isEdit ? ("Sửa Mẫu Giày: " + esc(editSP.getMaSP())) : "Thêm Mẫu Giày Mới" %></h3>
        <form method="post" action="<%=ctx%>/manager/san-pham" enctype="multipart/form-data">
            <input type="hidden" name="action" value="<%= isEdit ? "update" : "add" %>">

            <div class="form-grid">
                <div class="form-group">
                    <label>Mã giày:</label>
                    <input type="text" name="maSP" value="<%= isEdit ? esc(editSP.getMaSP()) : "" %>"
                           placeholder="VD: A004" <%= isEdit ? "readonly" : "required" %>>
                </div>
                <div class="form-group">
                    <label>Tên mẫu giày:</label>
                    <input type="text" name="tenSP" value="<%= isEdit ? esc(editSP.getTenSP()) : "" %>"
                           placeholder="Nhập tên giày..." required>
                </div>
                <div class="form-group">
                    <label>Giá bán (VNĐ):</label>
                    <input type="number" name="giaBan" min="1000" step="1000"
                           value="<%= (isEdit && editSP.getGiaBan() != null) ? editSP.getGiaBan().longValue() : "" %>" required>
                </div>

                <div class="form-group">
                    <label>Danh mục:</label>
                    <select name="maDM">
                        <% for (DanhMuc dm : danhMucList) { %>
                            <option value="<%=dm.getMaDM()%>" <%= (isEdit && editSP.getMaDM() == dm.getMaDM()) ? "selected" : "" %>>
                                <%=esc(dm.getTenDM())%>
                            </option>
                        <% } %>
                    </select>
                </div>
                <div class="form-group">
                    <label>Hình ảnh sản phẩm <%= isEdit ? "(Bỏ trống nếu giữ ảnh cũ)" : "" %>:</label>
                    <input type="file" name="hinhAnh" accept="image/*">
                </div>
                <div class="form-group">
                    <label>Trạng thái:</label>
                    <select name="trangThai">
                        <option value="1" <%= (!isEdit || editSP.isTrangThai()) ? "selected" : "" %>>Đang kinh doanh</option>
                        <option value="0" <%= (isEdit && !editSP.isTrangThai()) ? "selected" : "" %>>Ngừng kinh doanh</option>
                    </select>
                </div>
            </div>

            <div class="stock-box">
                <div class="stock-header">
                    <span>Số lượng tồn kho theo kích cỡ (đôi):</span>
                    <div class="quick-fill">
                        <input type="number" id="quickQtyInput" min="0" value="10" placeholder="Số lượng">
                        <button type="button" class="btn btn-gray" style="padding:6px 12px; font-size:12.5px;" onclick="applyAllSizes()">Áp dụng cho tất cả size</button>
                    </div>
                </div>
                <div class="size-grid">
                    <% for (KichCo kc : kichCoList) {
                        int qtyVal = isEdit ? editStockMap.getOrDefault(kc.getMaKichCo(), 0) : 10;
                    %>
                        <div class="size-item">
                            <label>Size <%=esc(kc.getTenKichCo())%></label>
                            <input type="number" class="size-qty-input" name="qty_<%=kc.getMaKichCo()%>" min="0" value="<%=qtyVal%>">
                        </div>
                    <% } %>
                </div>
            </div>

            <button type="submit" class="btn btn-blue"><%= isEdit ? "Lưu cập nhật" : "Thêm sản phẩm" %></button>
            <% if (isEdit) { %>
                <a href="<%=ctx%>/manager/san-pham" class="btn btn-gray" style="margin-left:8px;">Hủy sửa</a>
            <% } %>
        </form>
    </div>

    <div class="card">
        <h3>Danh Sách Sản Phẩm (<%=list.size()%> mẫu)</h3>
        <form class="search-bar" method="get" action="<%=ctx%>/manager/san-pham">
            <input type="text" name="q" value="<%=esc(keyword)%>" placeholder="Tìm kiếm theo mã giày (VD: A001) hoặc tên mẫu giày...">
            <select name="maDM">
                <option value="0">-- Tất cả danh mục --</option>
                <% for (DanhMuc dm : danhMucList) { %>
                    <option value="<%=dm.getMaDM()%>" <%= selectedDM == dm.getMaDM() ? "selected" : "" %>>
                        <%=esc(dm.getTenDM())%>
                    </option>
                <% } %>
            </select>
            <button type="submit" class="btn btn-dark">Tìm kiếm</button>
            <a href="<%=ctx%>/manager/san-pham" class="btn btn-gray">Đặt lại</a>
        </form>

        <table>
            <thead>
            <tr>
                <th>Hình ảnh</th>
                <th>Mã SP</th>
                <th>Tên mẫu giày</th>
                <th>Danh mục</th>
                <th>Giá bán</th>
                <th>Số lượng tồn</th>
                <th>Trạng thái</th>
                <th>Thao tác</th>
            </tr>
            </thead>
            <tbody>
            <% for (SanPham sp : list) {
                String hinh = sp.getHinhAnh() != null ? sp.getHinhAnh() : "";
                if (hinh.startsWith("/")) hinh = hinh.substring(1);

                List<SanPhamKichCo> stocks = mapTonKho.get(sp.getMaSP());
                int tongTon = 0;
                if (stocks != null) {
                    for (SanPhamKichCo s : stocks) tongTon += s.getSoLuongTon();
                }
            %>
                <tr>
                    <td>
                        <% if (!hinh.isEmpty()) { %>
                            <img class="thumb" src="<%=ctx + "/" + esc(hinh)%>" alt="<%=esc(sp.getTenSP())%>">
                        <% } %>
                    </td>
                    <td><strong><%=esc(sp.getMaSP())%></strong></td>
                    <td><%=esc(sp.getTenSP())%></td>
                    <td><%=esc(dmNameMap.getOrDefault(sp.getMaDM(), ""))%></td>
                    <td style="font-weight:700; color:#e11d48;"><%=nf.format(sp.getGiaBan())%> đ</td>
                    <td>
                        <strong style="color:<%= tongTon > 0 ? "#059669" : "#dc2626" %>;"><%=tongTon%> đôi</strong>
                        <% if (stocks != null && !stocks.isEmpty()) { %>
                            <div class="size-tags">
                                <% for (SanPhamKichCo s : stocks) {
                                    if (s.getSoLuongTon() > 0) { %>
                                        <span class="size-tag">S<%=esc(s.getTenKichCo())%>: <%=s.getSoLuongTon()%></span>
                                <%  }
                                } %>
                            </div>
                        <% } %>
                    </td>
                    <td><%= sp.isTrangThai() ? "Đang bán" : "Ngừng bán" %></td>
                    <td style="white-space:nowrap;">
                        <a href="<%=ctx%>/manager/san-pham?action=edit&id=<%=esc(sp.getMaSP())%>" class="btn btn-sm-edit">Sửa</a>
                        <form method="post" action="<%=ctx%>/manager/san-pham" style="display:inline;" onsubmit="return confirm('Xác nhận xóa mẫu giày <%=esc(sp.getMaSP())%>?');">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="maSP" value="<%=esc(sp.getMaSP())%>">
                            <button type="submit" class="btn btn-sm-del">Xóa</button>
                        </form>
                    </td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>

<script>
    const applyAllSizes = () => {
        const val = document.getElementById('quickQtyInput').value;
        document.querySelectorAll('.size-qty-input').forEach(inp => {
            inp.value = val !== '' ? val : 0;
        });
    };
</script>
</body>
</html>