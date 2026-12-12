<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.util.ArrayList, java.text.NumberFormat, java.text.SimpleDateFormat, java.util.Locale, entity.HoaDonInfo" %>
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
    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm");

    @SuppressWarnings("unchecked")
    List<HoaDonInfo> list = (List<HoaDonInfo>) request.getAttribute("list");
    if (list == null) list = new ArrayList<>();

    double tongDoanhThuLoc = request.getAttribute("tongDoanhThuLoc") != null ? (Double) request.getAttribute("tongDoanhThuLoc") : 0;
    int soDonHoanThanh = request.getAttribute("soDonHoanThanh") != null ? (Integer) request.getAttribute("soDonHoanThanh") : 0;

    String keyword = request.getAttribute("keyword") != null ? request.getAttribute("keyword").toString() : "";
    String tuNgay = request.getAttribute("tuNgay") != null ? request.getAttribute("tuNgay").toString() : "";
    String denNgay = request.getAttribute("denNgay") != null ? request.getAttribute("denNgay").toString() : "";
    String trangThai = request.getAttribute("trangThai") != null ? request.getAttribute("trangThai").toString() : "";

    String hdError = (String) session.getAttribute("hdError");
    String hdSuccess = (String) session.getAttribute("hdSuccess");
    if (hdError != null) session.removeAttribute("hdError");
    if (hdSuccess != null) session.removeAttribute("hdSuccess");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Anh Em Cây Khế - <%= isManager ? "Quản Lý Hóa Đơn" : "Hóa Đơn Của Tôi" %></title>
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
        .card { background: #fff; border-radius: 12px; padding: 22px; box-shadow: 0 2px 8px rgba(15,23,42,0.06); border: 1px solid #e2e8f0; margin-bottom: 20px; }
        h3 { margin-top: 0; color: #162d50; }

        .alert-err { background: #fef2f2; border: 1px solid #fecaca; color: #b91c1c; padding: 11px 14px; border-radius: 8px; margin-bottom: 16px; font-weight: 600; }
        .alert-ok  { background: #ecfdf5; border: 1px solid #a7f3d0; color: #065f46; padding: 11px 14px; border-radius: 8px; margin-bottom: 16px; font-weight: 600; }

        .summary-row { display: flex; gap: 16px; margin-bottom: 18px; flex-wrap: wrap; }
        .summary-pill {
            background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 8px;
            padding: 12px 18px; font-size: 14px;
        }
        .summary-pill strong { color: #0d6efd; font-size: 16px; }

        .filter-bar { display: flex; flex-wrap: wrap; gap: 10px; margin-bottom: 18px; align-items: flex-end; }
        .filter-bar input, .filter-bar select {
            padding: 8px 11px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 13.5px; background: #fff;
        }
        .filter-bar label { display: block; font-size: 12.5px; font-weight: 600; color: #475569; margin-bottom: 4px; }

        .btn { padding: 8px 15px; border: none; border-radius: 6px; font-weight: 600; cursor: pointer; font-size: 13.5px; text-decoration: none; display: inline-block; }
        .btn-blue { background: #0d6efd; color: #fff; }
        .btn-gray { background: #e2e8f0; color: #334155; }
        .btn-sm-view { background: #eff6ff; color: #1d4ed8; border: 1px solid #bfdbfe; padding: 5px 10px; font-size: 12.5px; }
        .btn-sm-cancel { background: #fee2e2; color: #dc2626; padding: 5px 10px; font-size: 12.5px; }

        table { width: 100%; border-collapse: collapse; font-size: 14px; }
        th { background: #f8fafc; color: #475569; padding: 11px 10px; border-bottom: 2px solid #e2e8f0; text-align: left; }
        td { padding: 11px 10px; border-bottom: 1px solid #f1f5f9; }
        .badge-ok { background: #dcfce7; color: #15803d; padding: 4px 9px; border-radius: 999px; font-size: 12px; font-weight: 700; }
        .badge-cancel { background: #fee2e2; color: #b91c1c; padding: 4px 9px; border-radius: 999px; font-size: 12px; font-weight: 700; }
    </style>
</head>
<body>

<div class="topbar">
    <div class="brand">Anh Em Cây Khế - <%= isManager ? "QUẢN LÝ HÓA ĐƠN" : "HÓA ĐƠN CỦA TÔI" %></div>
    <nav class="nav-links">
        <a href="<%=homeUrl%>">Trang chủ</a>
        <a href="<%=ctx%>/ban-hang">Bán hàng</a>
        <a href="<%=hdUrl%>" class="active"><%= isManager ? "Hóa đơn" : "Hóa đơn của tôi" %></a>
        <% if (isManager) { %>
            <a href="<%=ctx%>/manager/san-pham">Sản phẩm</a>
            <a href="<%=ctx%>/manager/thong-ke">Thống kê</a>
        <% } %>
        <a href="<%=ctx%>/dang-xuat">Đăng xuất</a>
    </nav>
</div>

<div class="container">
    <% if (hdError != null) { %><div class="alert-err"><%=esc(hdError)%></div><% } %>
    <% if (hdSuccess != null) { %><div class="alert-ok"><%=esc(hdSuccess)%></div><% } %>

    <div class="card">
        <h3><%= isManager ? "Danh Sách Toàn Bộ Hóa Đơn" : "Danh Sách Hóa Đơn Bạn Đã Lập" %></h3>

        <div class="summary-row">
            <div class="summary-pill">Tổng số đơn: <strong><%=list.size()%></strong> đơn (<%=soDonHoanThanh%> hoàn thành)</div>
            <div class="summary-pill">Tổng doanh thu hoàn thành: <strong style="color:#16a34a;"><%=nf.format(tongDoanhThuLoc)%> đ</strong></div>
        </div>

        <form class="filter-bar" method="get" action="<%=hdUrl%>">
            <div>
                <label>Mã hóa đơn:</label>
                <input type="text" name="q" value="<%=esc(keyword)%>" placeholder="VD: 12...">
            </div>
            <div>
                <label>Từ ngày:</label>
                <input type="date" name="tuNgay" value="<%=esc(tuNgay)%>">
            </div>
            <div>
                <label>Đến ngày:</label>
                <input type="date" name="denNgay" value="<%=esc(denNgay)%>">
            </div>
            <div>
                <label>Trạng thái:</label>
                <select name="trangThai">
                    <option value="">-- Tất cả --</option>
                    <option value="1" <%= "1".equals(trangThai) ? "selected" : "" %>>Hoàn thành</option>
                    <option value="0" <%= "0".equals(trangThai) ? "selected" : "" %>>Đã hủy</option>
                </select>
            </div>
            <div>
                <button type="submit" class="btn btn-blue">Lọc dữ liệu</button>
                <a href="<%=hdUrl%>" class="btn btn-gray" style="margin-left:4px;">Đặt lại</a>
            </div>
        </form>

        <table>
            <thead>
            <tr>
                <th>Mã HĐ</th>
                <th>Nhân viên lập</th>
                <th>Ngày lập</th>
                <th>Thanh toán</th>
                <th>Tổng tiền</th>
                <th>Trạng thái</th>
                <th>Thao tác</th>
            </tr>
            </thead>
            <tbody>
            <% if (!list.isEmpty()) {
                for (HoaDonInfo hd : list) {
                    int maHD = hd.getMaHD();
                    boolean active = hd.isTrangThai();
            %>
                <tr>
                    <td><strong>#<%=maHD%></strong></td>
                    <td><%=esc(hd.getTenNV())%></td>
                    <td><%= hd.getNgayLap() != null ? sdf.format(hd.getNgayLap()) : "" %></td>
                    <td><%=esc(hd.getPhuongThucTT())%></td>
                    <td style="font-weight:700; color:#dc2626;"><%=nf.format(hd.getTongTien())%> đ</td>
                    <td>
                        <% if (active) { %>
                            <span class="badge-ok">Hoàn thành</span>
                        <% } else { %>
                            <span class="badge-cancel">Đã hủy</span>
                        <% } %>
                    </td>
                    <td style="white-space:nowrap;">
                        <a href="<%=hdUrl%>?action=detail&id=<%=maHD%>" class="btn btn-sm-view">Xem chi tiết</a>
                        <% if (isManager && active) { %>
                            <form method="post" action="<%=hdUrl%>" style="display:inline;" onsubmit="return confirm('Xác nhận hủy Hóa đơn #<%=maHD%> và hoàn tồn kho?');">
                                <input type="hidden" name="action" value="cancel">
                                <input type="hidden" name="maHD" value="<%=maHD%>">
                                <button type="submit" class="btn btn-sm-cancel">Hủy đơn</button>
                            </form>
                        <% } %>
                    </td>
                </tr>
            <%  }
            } else { %>
                <tr>
                    <td colspan="7" style="text-align:center; padding:28px; color:#64748b;">Chưa có hóa đơn nào phù hợp.</td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>