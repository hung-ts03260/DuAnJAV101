
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page
	import="java.util.List,java.text.NumberFormat,java.util.Locale,entity.SanPham,entity.DanhMuc,entity.TaiKhoan,util.AuthUtil"%>

<%!private String esc(String s) {
		if (s == null)
			return "";
		return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'",
				"&#39;");
	}%>

<%
String ctx = request.getContextPath();
boolean manager = AuthUtil.isManager(request);
TaiKhoan user = AuthUtil.getUser(request);

String home = ctx + (manager ? "/manager/trang-chu" : "/nhan-vien/trang-chu");

List<SanPham> list = (List<SanPham>) request.getAttribute("list");

List<DanhMuc> danhMuc = (List<DanhMuc>) request.getAttribute("danhMucList");

String keyword = (String) request.getAttribute("keyword");

Integer selectedDM = (Integer) request.getAttribute("selectedDM");

NumberFormat vnd = NumberFormat.getIntegerInstance(Locale.forLanguageTag("vi-VN"));
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Trang chủ - DuAnJava</title>

<style>
* {
	box-sizing: border-box;
}

body {
	margin: 0;
	font-family: Arial, sans-serif;
	background: #f1f5f9;
	color: #1e293b;
}

.header {
	background: #172b4d;
	color: white;
	padding: 16px 5%;
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 20px;
	flex-wrap: wrap;
}

.logo {
	color: white;
	font-size: 22px;
	font-weight: bold;
	text-decoration: none;
}

.menu {
	display: flex;
	align-items: center;
	gap: 16px;
	flex-wrap: wrap;
}

.menu a {
	color: white;
	text-decoration: none;
	font-size: 14px;
}

.menu a:hover {
	color: #93c5fd;
}

.logout {
	background: #dc2626;
	padding: 9px 14px;
	border-radius: 6px;
}

.container {
	max-width: 1250px;
	margin: 30px auto;
	padding: 0 20px;
}

.welcome {
	color: #64748b;
}

.filter {
	background: white;
	padding: 18px;
	border-radius: 10px;
	display: flex;
	gap: 12px;
	margin: 24px 0;
	flex-wrap: wrap;
}

.filter input, .filter select {
	padding: 12px;
	border: 1px solid #cbd5e1;
	border-radius: 6px;
}

.filter input {
	flex: 1;
	min-width: 200px;
}

.filter button {
	padding: 12px 20px;
	background: #2563eb;
	color: white;
	border: none;
	border-radius: 6px;
	cursor: pointer;
}

.products {
	display: grid;
	grid-template-columns: repeat(4, 1fr);
	gap: 20px;
}

.product {
	background: white;
	border-radius: 12px;
	overflow: hidden;
	box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
}

.product img {
	width: 100%;
	height: 210px;
	object-fit: contain;
	padding: 15px;
	background: #f8fafc;
}

.product-info {
	padding: 18px;
}

.product h3 {
	font-size: 16px;
	margin: 0 0 10px;
}

.brand {
	color: #64748b;
	font-size: 14px;
}

.price {
	color: #dc2626;
	font-size: 20px;
	font-weight: bold;
	margin-top: 12px;
}

.empty {
	padding: 30px;
	background: white;
	border-radius: 10px;
}

@media ( max-width : 1000px) {
	.products {
		grid-template-columns: repeat(3, 1fr);
	}
}

@media ( max-width : 700px) {
	.products {
		grid-template-columns: repeat(2, 1fr);
	}
}

@media ( max-width : 450px) {
	.products {
		grid-template-columns: 1fr;
	}
}
</style>
</head>

<body>

	<!-- THANH MENU -->
	<header class="header">

		<a class="logo" href="<%=home%>"> DUANJAVA </a>

		<nav class="menu">

			<a href="<%=home%>">Trang chủ</a> <a href="<%=home%>#san-pham">Sản
				phẩm</a>

			<%
			if (manager) {
			%>

			<a href="<%=ctx%>/manager/danh-muc"> Danh mục </a> <a
				href="<%=ctx%>/manager/san-pham"> Quản lý sản phẩm </a> <a
				href="<%=ctx%>/manager/nhan-vien"> Quản lý nhân viên </a>

			<%
			}
			%>

			<a class="logout" href="<%=ctx%>/dang-xuat"> Đăng xuất </a>

		</nav>
	</header>

	<main class="container">

		<h1>GIÀY THỂ THAO</h1>

		<p class="welcome">
			Xin chào, <strong><%=esc(user.getTenDangNhap())%></strong> |
			<%=manager ? "Quản lý" : "Nhân viên"%>
		</p>

		<h2 id="san-pham">Danh sách sản phẩm</h2>

		<!-- TIM KIEM VA LOC -->
		<form class="filter" action="<%=home%>" method="get">

			<input type="search" name="q"
				placeholder="Tìm tên giày, thương hiệu..."
				value="<%=esc(keyword)%>"> <select name="maDM">

				<option value="0">Tất cả danh mục</option>

				<%
				if (danhMuc != null) {
					for (DanhMuc dm : danhMuc) {
				%>

				<option value="<%=dm.getMaDM()%>"
					<%=selectedDM != null && selectedDM == dm.getMaDM() ? "selected" : ""%>>
					<%=esc(dm.getTenDM())%>
				</option>

				<%
				}
				}
				%>

			</select>

			<button type="submit">Tìm kiếm</button>

		</form>

		<p>
			Có <strong><%=list == null ? 0 : list.size()%></strong> sản phẩm
			phù hợp
		</p>

		<!-- DANH SACH SAN PHAM -->
		<%
		if (list != null && !list.isEmpty()) {
		%>

		<div class="products">

			<%
			for (SanPham sp : list) {
				String hinh = sp.getHinhAnh();

				if (hinh == null)
					hinh = "";

				// Database luu duong dan images/products/...
				if (hinh.startsWith("/")) {
					hinh = hinh.substring(1);
				}
			%>

			<article class="product">

				<img src="<%=ctx + "/" + esc(hinh)%>"
					alt="<%=esc(sp.getTenSP())%>" loading="lazy">

				<div class="product-info">

					<h3><%=esc(sp.getTenSP())%></h3>

					<div class="brand">
						<%=esc(sp.getThuongHieu())%>
					</div>

					<div class="price">
						<%=vnd.format(sp.getGiaBan())%>
						₫
					</div>

				</div>

			</article>

			<%
			}
			%>

		</div>

		<%
		} else {
		%>

		<div class="empty">Không tìm thấy sản phẩm phù hợp.</div>

		<%
		}
		%>

	</main>

</body>
</html>
