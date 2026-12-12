<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.util.ArrayList, java.text.NumberFormat, java.text.SimpleDateFormat, java.util.Locale, entity.ThongKeDoanhThu, entity.ThongKeSanPham" %>
<%
    String ctx = request.getContextPath();
    NumberFormat nf = NumberFormat.getInstance(Locale.forLanguageTag("vi-VN"));
    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");

    String tuNgay = request.getAttribute("tuNgay") != null ? request.getAttribute("tuNgay").toString() : "";
    String denNgay = request.getAttribute("denNgay") != null ? request.getAttribute("denNgay").toString() : "";

    @SuppressWarnings("unchecked")
    List<ThongKeSanPham> top5SanPham = (List<ThongKeSanPham>) request.getAttribute("top5SanPham");
    if (top5SanPham == null) top5SanPham = new ArrayList<>();

    @SuppressWarnings("unchecked")
    List<ThongKeDoanhThu> listDoanhThu = (List<ThongKeDoanhThu>) request.getAttribute("listDoanhThu");
    if (listDoanhThu == null) listDoanhThu = new ArrayList<>();

    Object tongDoanhThuObj = request.getAttribute("tongDoanhThu");
    Object donThanhCongObj = request.getAttribute("donThanhCong");
    Object donDaHuyObj = request.getAttribute("donDaHuy");

    String tongDoanhThuStr = (tongDoanhThuObj instanceof Number) ? nf.format(tongDoanhThuObj) : "0";
    String donThanhCongStr = (donThanhCongObj instanceof Number) ? nf.format(donThanhCongObj) : "0";
    String donDaHuyStr = (donDaHuyObj instanceof Number) ? nf.format(donDaHuyObj) : "0";
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Anh Em Cây Khế - Thống Kê Doanh Thu</title>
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
        h2, h3 { margin-top: 0; color: #162d50; }

        .filter-bar { display: flex; flex-wrap: wrap; align-items: flex-end; gap: 14px; }
        .filter-bar label { display: block; font-size: 13px; font-weight: 600; margin-bottom: 5px; color: #475569; }
        .filter-bar input[type="date"] { padding: 8px 12px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 14px; }

        .btn { padding: 9px 18px; border: none; border-radius: 6px; font-weight: 600; cursor: pointer; font-size: 13.5px; text-decoration: none; display: inline-block; }
        .btn-blue { background: #0d6efd; color: #fff; }
        .btn-gray { background: #e2e8f0; color: #334155; }

        .kpi-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 18px; margin-bottom: 20px; }
        .kpi-card { background: #fff; border-radius: 12px; padding: 20px; border: 1px solid #e2e8f0; box-shadow: 0 2px 8px rgba(15,23,42,0.05); }
        .kpi-title { font-size: 13.5px; color: #64748b; font-weight: 600; margin-bottom: 8px; }
        .kpi-value { font-size: 26px; font-weight: 700; color: #162d50; }
        .kpi-revenue .kpi-value { color: #16a34a; }
        .kpi-cancel .kpi-value { color: #dc2626; }

        table { width: 100%; border-collapse: collapse; font-size: 14px; }
        th { background: #f8fafc; color: #475569; padding: 11px 10px; border-bottom: 2px solid #e2e8f0; text-align: left; }
        td { padding: 10px; border-bottom: 1px solid #f1f5f9; vertical-align: middle; }
        .thumb { width: 48px; height: 48px; object-fit: contain; background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 6px; padding: 2px; }
    </style>
</head>
<body>

<div class="topbar">
    <div class="brand">Anh Em Cây Khế - THỐNG KÊ DOANH THU</div>
    <nav class="nav-links">
        <a href="<%=ctx%>/manager/trang-chu">Trang chủ</a>
        <a href="<%=ctx%>/ban-hang">Bán hàng</a>
        <a href="<%=ctx%>/manager/danh-muc">Danh mục</a>
        <a href="<%=ctx%>/manager/san-pham">Sản phẩm</a>
        <a href="<%=ctx%>/manager/nhan-vien">Nhân viên</a>
        <a href="<%=ctx%>/manager/hoa-don">Hóa đơn</a>
        <a href="<%=ctx%>/manager/thong-ke" class="active">Thống kê</a>
        <a href="<%=ctx%>/dang-xuat">Đăng xuất</a>
    </nav>
</div>

<div class="container">
    <div class="card">
        <h3>Lọc Thời Gian Thống Kê</h3>
        <form class="filter-bar" method="get" action="<%=ctx%>/manager/thong-ke">
            <div>
                <label>Từ ngày:</label>
                <input type="date" name="tuNgay" value="<%=tuNgay%>">
            </div>
            <div>
                <label>Đến ngày:</label>
                <input type="date" name="denNgay" value="<%=denNgay%>">
            </div>
            <div>
                <button type="submit" class="btn btn-blue">Xem thống kê</button>
                <a href="<%=ctx%>/manager/thong-ke" class="btn btn-gray" style="margin-left:6px;">30 ngày gần nhất</a>
            </div>
        </form>
    </div>

    <div class="kpi-grid">
        <div class="kpi-card kpi-revenue">
            <div class="kpi-title">TỔNG DOANH THU</div>
            <div class="kpi-value"><%=tongDoanhThuStr%> đ</div>
        </div>
        <div class="kpi-card">
            <div class="kpi-title">ĐƠN HÀNG THÀNH CÔNG</div>
            <div class="kpi-value"><%=donThanhCongStr%> đơn</div>
        </div>
        <div class="kpi-card kpi-cancel">
            <div class="kpi-title">ĐƠN HÀNG ĐÃ HỦY</div>
            <div class="kpi-value"><%=donDaHuyStr%> đơn</div>
        </div>
    </div>

    <div class="card">
        <h3>Top 5 Sản Phẩm Bán Chạy</h3>
        <table>
            <thead>
            <tr>
                <th>Top</th>
                <th>Hình ảnh</th>
                <th>Mã SP</th>
                <th>Tên mẫu giày</th>
                <th>Danh mục</th>
                <th>Số lượng bán</th>
                <th>Doanh thu</th>
            </tr>
            </thead>
            <tbody>
            <% if (!top5SanPham.isEmpty()) {
                int rank = 1;
                for (ThongKeSanPham sp : top5SanPham) {
                    String hinh = sp.getHinhAnh() != null ? sp.getHinhAnh() : "";
                    if (hinh.startsWith("/")) hinh = hinh.substring(1);
            %>
                <tr>
                    <td><strong>#<%=rank++%></strong></td>
                    <td>
                        <% if (!hinh.isEmpty()) { %>
                            <img class="thumb" src="<%=ctx + "/" + hinh%>" alt="<%=sp.getTenSP()%>">
                        <% } %>
                    </td>
                    <td><strong><%=sp.getMaSP() != null ? sp.getMaSP() : ""%></strong></td>
                    <td><%=sp.getTenSP()%></td>
                    <td><%=sp.getTenDM() != null ? sp.getTenDM() : ""%></td>
                    <td><strong><%=sp.getTongSoLuong()%></strong> đôi</td>
                    <td style="font-weight:700; color:#16a34a;"><%= sp.getTongDoanhThu() != null ? nf.format(sp.getTongDoanhThu()) : "0" %> đ</td>
                </tr>
            <%  }
            } else { %>
                <tr>
                    <td colspan="7" style="text-align:center; padding:20px; color:#64748b;">Chưa có dữ liệu bán hàng trong khoảng thời gian này.</td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>

    <div class="card">
        <h3>Chi Tiết Doanh Thu Theo Ngày</h3>
        <table>
            <thead>
            <tr>
                <th>Ngày</th>
                <th>Số đơn hàng</th>
                <th>Doanh thu trong ngày</th>
            </tr>
            </thead>
            <tbody>
            <% if (!listDoanhThu.isEmpty()) {
                for (ThongKeDoanhThu dt : listDoanhThu) {
            %>
                <tr>
                    <td><strong><%= dt.getNgay() != null ? sdf.format(dt.getNgay()) : "" %></strong></td>
                    <td><%=dt.getSoDonHang()%> đơn</td>
                    <td style="font-weight:700; color:#0d6efd;"><%= dt.getDoanhThu() != null ? nf.format(dt.getDoanhThu()) : "0" %> đ</td>
                </tr>
            <%  }
            } else { %>
                <tr>
                    <td colspan="3" style="text-align:center; padding:20px; color:#64748b;">Không có hóa đơn nào trong khoảng thời gian đã chọn.</td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
</div>
</body>
</html>