<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*,java.text.NumberFormat,entity.SanPham,entity.DanhMuc,entity.SanPhamKichCo,entity.CartItem,entity.TaiKhoan,util.AuthUtil"%>

<%!private String esc(String s) {
    if (s == null) return "";
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
}%>

<%
String ctx = request.getContextPath();
boolean manager = AuthUtil.isManager(request);
TaiKhoan user = AuthUtil.getUser(request);

String home = ctx + (manager ? "/manager/trang-chu" : "/nhan-vien/trang-chu");

@SuppressWarnings("unchecked")
List<SanPham> list = (List<SanPham>) request.getAttribute("list");

@SuppressWarnings("unchecked")
List<DanhMuc> danhMuc = (List<DanhMuc>) request.getAttribute("danhMucList");

@SuppressWarnings("unchecked")
Map<String, List<SanPhamKichCo>> mapVariants = (Map<String, List<SanPhamKichCo>>) request.getAttribute("mapVariants");
if (mapVariants == null) mapVariants = new HashMap<>();

@SuppressWarnings("unchecked")
List<CartItem> cart = (List<CartItem>) session.getAttribute("POS_CART");
int cartCount = 0;
if (cart != null) {
    for (CartItem c : cart) cartCount += c.getSoLuong();
}

String posError = (String) session.getAttribute("posError");
String posSuccess = (String) session.getAttribute("posSuccess");
if (posError != null) session.removeAttribute("posError");
if (posSuccess != null) session.removeAttribute("posSuccess");

String keyword = (String) request.getAttribute("keyword");
Integer selectedDM = (Integer) request.getAttribute("selectedDM");

NumberFormat vnd = NumberFormat.getIntegerInstance(Locale.forLanguageTag("vi-VN"));
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Trang chủ - Anh Em Cây Khế</title>

<style>
* { box-sizing: border-box; }
body { margin: 0; font-family: Arial, sans-serif; background: #f1f5f9; color: #1e293b; }
.header {
	background: #172b4d; color: white; padding: 16px 5%;
	display: flex; align-items: center; justify-content: space-between; gap: 20px; flex-wrap: wrap;
}
.logo { color: white; font-size: 22px; font-weight: bold; text-decoration: none; }
.menu { display: flex; align-items: center; gap: 16px; flex-wrap: wrap; }
.menu a { color: white; text-decoration: none; font-size: 14px; }
.menu a:hover { color: #93c5fd; }
.cart-badge {
	background: #0d6efd; padding: 7px 12px; border-radius: 6px; font-weight: bold;
}
.logout { background: #dc2626; padding: 9px 14px; border-radius: 6px; }
.container { max-width: 1250px; margin: 30px auto; padding: 0 20px; }
.welcome { color: #64748b; }

.alert-err { background: #fef2f2; border: 1px solid #fecaca; color: #b91c1c; padding: 12px 16px; border-radius: 8px; margin-bottom: 18px; font-weight: bold; }
.alert-ok  { background: #ecfdf5; border: 1px solid #a7f3d0; color: #065f46; padding: 12px 16px; border-radius: 8px; margin-bottom: 18px; font-weight: bold; display: flex; justify-content: space-between; align-items: center; }

.filter {
	background: white; padding: 18px; border-radius: 10px;
	display: flex; gap: 12px; margin: 24px 0; flex-wrap: wrap;
}
.filter input, .filter select { padding: 12px; border: 1px solid #cbd5e1; border-radius: 6px; }
.filter input { flex: 1; min-width: 200px; }
.filter button { padding: 12px 20px; background: #2563eb; color: white; border: none; border-radius: 6px; cursor: pointer; font-weight: bold; }

.products { display: grid; grid-template-columns: repeat(4, 1fr); gap: 20px; }
.product {
	background: white; border-radius: 12px; overflow: hidden;
	box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06); display: flex; flex-direction: column;
}
.product img { width: 100%; height: 200px; object-fit: contain; padding: 15px; background: #f8fafc; }
.product-info { padding: 16px; display: flex; flex-direction: column; flex: 1; }
.product h3 { font-size: 15.5px; margin: 0 0 6px; }
.brand { color: #64748b; font-size: 13px; }
.price { color: #dc2626; font-size: 18px; font-weight: bold; margin: 10px 0 12px; }

.add-cart-form { margin-top: auto; display: flex; flex-direction: column; gap: 8px; }
.add-row { display: flex; gap: 6px; }
.add-row select { flex: 1; padding: 7px 8px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 13px; background: #fff; }
.add-row input[type="number"] { width: 58px; padding: 7px 6px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 13px; text-align: center; }
.btn-add-cart {
	width: 100%; padding: 9px; background: #0d6efd; color: #fff;
	border: none; border-radius: 6px; font-weight: bold; font-size: 13.5px; cursor: pointer;
}
.btn-add-cart:hover { background: #0b5ed7; }
.out-stock {
	margin-top: auto; text-align: center; padding: 8px;
	background: #f1f5f9; color: #64748b; border-radius: 6px; font-size: 13px; font-weight: bold;
}

.empty { padding: 30px; background: white; border-radius: 10px; }

@media (max-width: 1000px) { .products { grid-template-columns: repeat(3, 1fr); } }
@media (max-width: 700px) { .products { grid-template-columns: repeat(2, 1fr); } }
@media (max-width: 450px) { .products { grid-template-columns: 1fr; } }
</style>
</head>

<body>

	<header class="header">
		<a class="logo" href="<%=home%>">Anh Em Cây Khế</a>

		<nav class="menu">
			<a href="<%=home%>">Trang chủ</a>
			<a href="<%=home%>#san-pham">Sản phẩm</a>
			<a class="cart-badge" href="<%=ctx%>/ban-hang">Bán hàng (<%=cartCount%>)</a>

			<% if (manager) { %>
				<a href="<%=ctx%>/manager/danh-muc">Danh mục</a>
				<a href="<%=ctx%>/manager/san-pham">Quản lý sản phẩm</a>
				<a href="<%=ctx%>/manager/nhan-vien">Quản lý nhân viên</a>
				<a href="<%=ctx%>/manager/hoa-don">Quản lý hóa đơn</a>
				<a href="<%=ctx%>/manager/thong-ke">Thống kê</a>
			<% } else { %>
				<a href="<%=ctx%>/nhan-vien/hoa-don">Hóa đơn của tôi</a>
			<% } %>

			<a class="logout" href="<%=ctx%>/dang-xuat">Đăng xuất</a>
		</nav>
	</header>

	<main class="container">
		<% if (posError != null) { %>
			<div class="alert-err"><%=esc(posError)%></div>
		<% } %>
		<% if (posSuccess != null) { %>
			<div class="alert-ok">
				<span><%=esc(posSuccess)%></span>
				<a href="<%=ctx%>/ban-hang" style="background:#059669; color:#fff; padding:6px 12px; border-radius:6px; text-decoration:none; font-size:13px;">Tới giỏ &amp; Thanh toán →</a>
			</div>
		<% } %>

		<h1>GIÀY THỂ THAO</h1>

		<p class="welcome">
			Xin chào, <strong><%=esc(user != null ? user.getTenDangNhap() : "")%></strong> |
			<%=manager ? "Quản lý" : "Nhân viên"%>
		</p>

		<h2 id="san-pham">Danh sách sản phẩm</h2>

		<form class="filter" action="<%=home%>" method="get">
			<input type="search" name="q" placeholder="Tìm tên giày, mã giày..." value="<%=esc(keyword)%>">
			<select name="maDM">
				<option value="0">Tất cả danh mục</option>
				<% if (danhMuc != null) {
					for (DanhMuc dm : danhMuc) { %>
						<option value="<%=dm.getMaDM()%>" <%=selectedDM != null && selectedDM == dm.getMaDM() ? "selected" : ""%>>
							<%=esc(dm.getTenDM())%>
						</option>
				<%  }
				} %>
			</select>
			<button type="submit">Tìm kiếm</button>
		</form>

		<p>Có <strong><%=list == null ? 0 : list.size()%></strong> sản phẩm phù hợp</p>

		<% if (list != null && !list.isEmpty()) { %>
		<div class="products">
			<%
			for (SanPham sp : list) {
				String hinh = sp.getHinhAnh();
				if (hinh == null) hinh = "";
				if (hinh.startsWith("/")) hinh = hinh.substring(1);
				List<SanPhamKichCo> variants = mapVariants.get(sp.getMaSP());
			%>
			<article class="product">
				<img src="<%=ctx + "/" + esc(hinh)%>" alt="<%=esc(sp.getTenSP())%>">

				<div class="product-info">
					<h3><%=esc(sp.getTenSP())%></h3>
					<div class="brand"><%=esc(sp.getThuongHieu())%></div>
					<div class="price"><%=vnd.format(sp.getGiaBan())%> ₫</div>

					<% if (variants != null && !variants.isEmpty()) { %>
						<form class="add-cart-form" method="post" action="<%=ctx%>/ban-hang">
							<input type="hidden" name="action" value="add">
							<input type="hidden" name="from" value="home">
							<div class="add-row">
								<select name="maSPKC" required>
									<% for (SanPhamKichCo v : variants) { %>
										<option value="<%=v.getMaSPKC()%>">Size <%=esc(v.getTenKichCo())%> (Còn: <%=v.getSoLuongTon()%>)</option>
									<% } %>
								</select>
								<input type="number" name="soLuong" value="1" min="1" required title="Số lượng">
							</div>
							<button type="submit" class="btn-add-cart">+ Thêm vào giỏ</button>
						</form>
					<% } else { %>
						<div class="out-stock">Tạm hết hàng</div>
					<% } %>
				</div>
			</article>
			<% } %>
		</div>
		<% } else { %>
			<div class="empty">Không tìm thấy sản phẩm phù hợp.</div>
		<% } %>
	</main>

</body>
</html>