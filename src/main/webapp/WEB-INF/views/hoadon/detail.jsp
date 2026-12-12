<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.util.ArrayList, java.text.NumberFormat, java.text.SimpleDateFormat, java.util.Locale, entity.HoaDonInfo, entity.ChiTietHoaDonInfo" %>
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
    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm:ss");

    HoaDonInfo hd = (HoaDonInfo) request.getAttribute("hoaDon");
    if (hd == null) hd = new HoaDonInfo();

    @SuppressWarnings("unchecked")
    List<ChiTietHoaDonInfo> chiTietList = (List<ChiTietHoaDonInfo>) request.getAttribute("chiTietList");
    if (chiTietList == null) chiTietList = new ArrayList<>();

    boolean active = hd.isTrangThai();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Chi Tiết Hóa Đơn #<%=hd.getMaHD()%></title>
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

        .container { max-width: 960px; margin: 26px auto; padding: 0 20px 44px; }
        .card { background: #fff; border-radius: 12px; padding: 26px; box-shadow: 0 2px 8px rgba(15,23,42,0.06); border: 1px solid #e2e8f0; }

        .header-row { display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #e2e8f0; padding-bottom: 16px; margin-bottom: 18px; }
        .info-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 10px 24px; background: #f8fafc; padding: 16px; border-radius: 8px; margin-bottom: 20px; font-size: 14px; }

        table { width: 100%; border-collapse: collapse; font-size: 14px; margin-bottom: 20px; }
        th { background: #f8fafc; color: #475569; padding: 10px; border-bottom: 2px solid #e2e8f0; text-align: left; }
        td { padding: 10px; border-bottom: 1px solid #f1f5f9; vertical-align: middle; }
        .thumb { width: 46px; height: 46px; object-fit: contain; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 6px; padding: 2px; }

        .totals { max-width: 340px; margin-left: auto; font-size: 14.5px; }
        .totals div { display: flex; justify-content: space-between; padding: 6px 0; }
        .totals .grand { font-size: 18px; font-weight: 800; color: #dc2626; border-top: 2px solid #e2e8f0; padding-top: 10px; margin-top: 6px; }

        .btn { padding: 9px 16px; border: none; border-radius: 6px; font-weight: 600; cursor: pointer; font-size: 13.5px; text-decoration: none; display: inline-block; }
        .btn-gray { background: #e2e8f0; color: #334155; }
        .btn-blue { background: #0d6efd; color: #fff; }
        @media print { .topbar, .no-print { display: none !important; } body { background: #fff; } .card { box-shadow: none; border: none; } }
    </style>
</head>
<body>

<div class="topbar">
    <div class="brand">Anh Em Cây Khế - CHI TIẾT HÓA ĐƠN</div>
    <nav class="nav-links">
        <a href="<%=homeUrl%>">Trang chủ</a>
        <a href="<%=ctx%>/ban-hang">Bán hàng</a>
        <a href="<%=hdUrl%>" class="active"><%= isManager ? "Hóa đơn" : "Hóa đơn của tôi" %></a>
        <a href="<%=ctx%>/dang-xuat">Đăng xuất</a>
    </nav>
</div>

<div class="container">
    <div class="card">
        <div class="header-row">
            <div>
                <h2 style="margin:0; color:#162d50;">HÓA ĐƠN BÁN HÀNG #<%=hd.getMaHD()%></h2>
                <small style="color:#64748b;">Cửa hàng giày thể thao Anh Em Cây Khế</small>
            </div>
            <div class="no-print" style="display:flex; gap:8px;">
                <button type="button" class="btn btn-blue" onclick="window.print()">In hóa đơn</button>
                <a href="<%=hdUrl%>" class="btn btn-gray">← Quay lại</a>
            </div>
        </div>

        <div class="info-grid">
            <div><strong>Nhân viên lập:</strong> <%=esc(hd.getTenNV())%></div>
            <div><strong>Ngày lập:</strong> <%= hd.getNgayLap() != null ? sdf.format(hd.getNgayLap()) : "" %></div>
            <div><strong>Phương thức thanh toán:</strong> <%=esc(hd.getPhuongThucTT())%></div>
            <div><strong>Trạng thái:</strong>
                <strong style="color:<%= active ? "#16a34a" : "#dc2626" %>;"><%= active ? "Hoàn thành" : "Đã hủy" %></strong>
            </div>
        </div>

        <table>
            <thead>
            <tr>
                <th>STT</th>
                <th>Hình ảnh</th>
                <th>Mã SP</th>
                <th>Tên mẫu giày</th>
                <th>Size</th>
                <th>Đơn giá</th>
                <th>SL</th>
                <th>Thành tiền</th>
            </tr>
            </thead>
            <tbody>
            <% int stt = 1;
               for (ChiTietHoaDonInfo item : chiTietList) {
                   String hinh = item.getHinhAnh() != null ? item.getHinhAnh() : "";
                   if (hinh.startsWith("/")) hinh = hinh.substring(1);
            %>
                <tr>
                    <td><%=stt++%></td>
                    <td>
                        <% if (!hinh.isEmpty()) { %>
                            <img class="thumb" src="<%=ctx + "/" + esc(hinh)%>" alt="">
                        <% } %>
                    </td>
                    <td><strong><%=esc(item.getMaSP())%></strong></td>
                    <td><%=esc(item.getTenSP())%></td>
                    <td>Size <%=esc(item.getTenKichCo())%></td>
                    <td><%=nf.format(item.getDonGia())%> đ</td>
                    <td><%=item.getSoLuong()%></td>
                    <td style="font-weight:700;"><%=nf.format(item.getThanhTien())%> đ</td>
                </tr>
            <% } %>
            </tbody>
        </table>

        <div class="totals">
            <div class="grand">
                <span>Tổng cộng:</span>
                <span><%=nf.format(hd.getTongTien())%> đ</span>
            </div>
            <div>
                <span>Tiền khách đưa:</span>
                <strong><%=nf.format(hd.getTienKhachDua())%> đ</strong>
            </div>
            <div>
                <span>Tiền thừa trả khách:</span>
                <strong style="color:#059669;"><%=nf.format(hd.getTienThua())%> đ</strong>
            </div>
        </div>
    </div>
</div>
</body>
</html>