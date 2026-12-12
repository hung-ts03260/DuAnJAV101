<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.text.NumberFormat, java.text.SimpleDateFormat, entity.HoaDon, entity.ChiTietHoaDon" %>
<%
    String ctx = request.getContextPath();
    HoaDon hoaDon = (HoaDon) request.getAttribute("hoaDon");
    List<ChiTietHoaDon> chiTietList = (List<ChiTietHoaDon>) request.getAttribute("chiTietList");
    String homeUrl = (String) request.getAttribute("homeUrl");
    if (homeUrl == null) homeUrl = ctx + "/trang-chu";
    NumberFormat nf = NumberFormat.getInstance(new Locale("vi", "VN"));
    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Hóa Đơn Thanh Toán</title>
    <style>
        body { font-family: Arial, sans-serif; background: #f4f6f9; margin: 0; padding: 30px; }
        .receipt { max-width: 680px; margin: 0 auto; background: #fff; padding: 28px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        h2 { text-align: center; color: #162d50; margin-top: 0; }
        table { width: 100%; border-collapse: collapse; margin: 18px 0; }
        th, td { border-bottom: 1px solid #dee2e6; padding: 10px 8px; text-align: left; }
        th { background: #f8f9fa; }
        .actions { display: flex; gap: 10px; justify-content: center; margin-top: 20px; }
        .btn { padding: 10px 18px; border-radius: 6px; text-decoration: none; color: #fff; font-weight: bold; border: none; cursor: pointer; }
        .btn-primary { background: #0d6efd; }
        .btn-secondary { background: #6c757d; }
    </style>
</head>
<body>
<div class="receipt">
    <h2>PHIẾU THANH TOÁN BÁN HÀNG</h2>
    <% if (hoaDon != null) { %>
        <p><strong>Mã hóa đơn:</strong> #<%=hoaDon.getMaHD()%></p>
        <p><strong>Ngày lập:</strong> <%=hoaDon.getNgayLap() != null ? sdf.format(hoaDon.getNgayLap()) : ""%></p>

        <table>
            <thead>
            <tr>
                <th>Sản phẩm</th>
                <th>SL</th>
                <th>Đơn giá</th>
                <th>Thành tiền</th>
            </tr>
            </thead>
            <tbody>
            <% if (chiTietList != null) {
                for (ChiTietHoaDon ct : chiTietList) { %>
                <tr>
                    <td><%=ct.getTenSP() != null ? ct.getTenSP() : ("Biến thể #" + ct.getMaSPKC())%></td>
                    <td><%=ct.getSoLuong()%></td>
                    <td><%=nf.format(ct.getDonGia())%> đ</td>
                    <td><%=nf.format(ct.getThanhTien())%> đ</td>
                </tr>
            <%  }
            } %>
            </tbody>
        </table>

        <p><strong>Tổng tiền:</strong> <span style="color:#d63384; font-size:18px;"><%=nf.format(hoaDon.getTongTien())%> đ</span></p>
        <p><strong>Tiền khách đưa:</strong> <%=nf.format(hoaDon.getTienKhachDua())%> đ</p>
        <p><strong>Tiền thừa trả khách:</strong> <strong style="color:#198754;"><%=nf.format(hoaDon.getTienThua())%> đ</strong></p>
    <% } %>

    <div class="actions">
        <button class="btn btn-primary" onclick="window.print()">In hóa đơn</button>
        <a class="btn btn-secondary" href="<%=ctx%>/ban-hang">Tiếp tục bán hàng</a>
        <a class="btn btn-secondary" href="<%=homeUrl%>">Về trang chủ</a>
    </div>
</div>
</body>
</html>