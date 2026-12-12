
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List,entity.NhanVien"%>

<%!private String esc(String s) {
		if (s == null)
			return "";
		return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'",
				"&#39;");
	}%>

<%
List<NhanVien> danhSach = (List<NhanVien>) request.getAttribute("danhSachNhanVien");

NhanVien editNV = (NhanVien) request.getAttribute("editNV");

boolean dangSua = editNV != null;

String context = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="vi">

<head>
<meta charset="UTF-8">
<title>Quản lý nhân viên</title>

<style>
body {
	font-family: Arial, sans-serif;
	background: #f1f5f9;
	padding: 30px;
	color: #1e293b;
}

.container {
	max-width: 1200px;
	margin: auto;
}

h1 {
	color: #1e40af;
}

h2 {
	margin-top: 0;
}

.card {
	background: white;
	padding: 25px;
	border-radius: 12px;
	margin-top: 20px;
	box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
}

.form-row {
	margin-bottom: 15px;
}

label {
	display: block;
	margin-bottom: 6px;
	font-weight: bold;
}

input, select {
	width: 100%;
	padding: 10px;
	border: 1px solid #ccc;
	border-radius: 6px;
	box-sizing: border-box;
}

.btn {
	display: inline-block;
	padding: 10px 15px;
	border: none;
	border-radius: 6px;
	cursor: pointer;
	color: white;
	text-decoration: none;
	font-size: 14px;
}

.btn-add {
	background: #2563eb;
}

.btn-edit {
	background: #f59e0b;
}

.btn-delete {
	background: #dc2626;
}

.btn-restore {
	background: #16a34a;
}

.btn-cancel {
	background: #64748b;
}

.btn:hover {
	opacity: 0.85;
}

.table-wrapper {
	overflow-x: auto;
}

table {
	width: 100%;
	border-collapse: collapse;
}

th, td {
	padding: 12px;
	border-bottom: 1px solid #ddd;
	text-align: left;
}

th {
	background: #eaf0ff;
	color: #1e40af;
}

.active {
	color: green;
	font-weight: bold;
}

.inactive {
	color: red;
	font-weight: bold;
}

.error {
	color: red;
	font-weight: bold;
}

.success {
	color: green;
	font-weight: bold;
}

.action-buttons {
	display: flex;
	gap: 8px;
	align-items: center;
}

.action-buttons form {
	margin: 0;
}

.action-buttons button {
	white-space: nowrap;
}
</style>

</head>

<body>

	<div class="container">

		<h1>QUẢN LÝ NHÂN VIÊN</h1>

		<a href="<%=context%>/manager/trang-chu"> ← Quay lại trang quản
			lý </a>

		<!-- FORM THÊM / SỬA NHÂN VIÊN -->
		<div class="card">

			<h2>
				<%=dangSua ? "Sửa thông tin nhân viên" : "Thêm nhân viên mới"%>
			</h2>

			<!-- THÔNG BÁO LỖI -->
			<%
			if (request.getAttribute("loi") != null) {
			%>
			<p class="error">
				<%=esc((String) request.getAttribute("loi"))%>
			</p>
			<%
			}
			%>

			<!-- THÔNG BÁO THÀNH CÔNG -->
			<%
			if ("1".equals(request.getParameter("success"))) {
			%>
			<p class="success">Thao tác thành công!</p>
			<%
			}
			%>

			<form action="<%=context%>/manager/nhan-vien" method="post">

				<input type="hidden" name="action"
					value="<%=dangSua ? "update" : "create"%>"> <input
					type="hidden" name="maNV"
					value="<%=dangSua ? editNV.getMaNV() : 0%>">

				<!-- HỌ TÊN -->
				<div class="form-row">
					<label>Họ tên</label> <input type="text" name="hoTen"
						maxlength="100"
						value="<%=dangSua ? esc(editNV.getHoTen()) : ""%>"
						required>
				</div>

				<!-- NGÀY SINH -->
				<div class="form-row">
					<label>Ngày sinh</label> <input type="date" name="ngaySinh"
						value="<%=dangSua && editNV.getNgaySinh() != null ? editNV.getNgaySinh().toString() : ""%>"
						required>
				</div>

				<!-- GIỚI TÍNH -->
				<div class="form-row">
					<label>Giới tính</label> <select name="gioiTinh">

						<option value="true"
							<%=!dangSua || editNV.isGioiTinh() ? "selected" : ""%>>
							Nam</option>

						<option value="false"
							<%=dangSua && !editNV.isGioiTinh() ? "selected" : ""%>>
							Nữ</option>

					</select>
				</div>

				<!-- SỐ ĐIỆN THOẠI -->
				<div class="form-row">
					<label>Số điện thoại</label> <input type="tel" name="soDienThoai"
						maxlength="11" pattern="0[0-9]{9,10}"
						value="<%=dangSua ? esc(editNV.getSoDienThoai()) : ""%>"
						required>
				</div>

				<!-- ĐỊA CHỈ -->
				<div class="form-row">
					<label>Địa chỉ</label> <input type="text" name="diaChi"
						maxlength="255"
						value="<%=dangSua ? esc(editNV.getDiaChi()) : ""%>"
						required>
				</div>

				<!-- NÚT THÊM / CẬP NHẬT -->
				<button type="submit" class="btn btn-add">
					<%=dangSua ? "Cập nhật nhân viên" : "Thêm nhân viên"%>
				</button>

				<!-- NÚT HỦY SỬA -->
				<%
				if (dangSua) {
				%>

				<a href="<%=context%>/manager/nhan-vien" class="btn btn-cancel">
					Hủy sửa </a>

				<%
				}
				%>

			</form>

		</div>


		<!-- DANH SÁCH NHÂN VIÊN -->
		<div class="card">

			<h2>Danh sách nhân viên</h2>

			<div class="table-wrapper">

				<table>

					<thead>
						<tr>
							<th>STT</th>
							<th>Mã NV</th>
							<th>Họ tên</th>
							<th>Giới tính</th>
							<th>Ngày sinh</th>
							<th>Số điện thoại</th>
							<th>Địa chỉ</th>
							<th>Trạng thái</th>
							<th>Thao tác</th>
						</tr>
					</thead>

					<tbody>

						<%
						if (danhSach != null && !danhSach.isEmpty()) {

							int stt = 1;

							for (NhanVien nv : danhSach) {
						%>

						<tr>

							<!-- STT -->
							<td><%=stt++%></td>

							<!-- MÃ NHÂN VIÊN -->
							<td><%=nv.getMaNV()%></td>

							<!-- HỌ TÊN -->
							<td><%=esc(nv.getHoTen())%></td>

							<!-- GIỚI TÍNH -->
							<td><%=nv.isGioiTinh() ? "Nam" : "Nữ"%></td>

							<!-- NGÀY SINH -->
							<td><%=nv.getNgaySinh() == null ? "" : nv.getNgaySinh()%></td>

							<!-- SỐ ĐIỆN THOẠI -->
							<td><%=esc(nv.getSoDienThoai())%></td>

							<!-- ĐỊA CHỈ -->
							<td><%=esc(nv.getDiaChi())%></td>

							<!-- TRẠNG THÁI -->
							<td>
								<%
								if (nv.isTrangThai()) {
								%> <span class="active"> Đang
									làm việc </span> <%
 } else {
 %> <span class="inactive"> Ngừng làm
									việc </span> <%
 }
 %>

							</td>

							<!-- THAO TÁC -->
							<td>

								<div class="action-buttons">

									<!-- NÚT SỬA -->
									<a class="btn btn-edit"
										href="<%=context%>/manager/nhan-vien?id=<%=nv.getMaNV()%>">
										Sửa </a>

									<!-- FORM XÓA / KHÔI PHỤC -->
									<form action="<%=context%>/manager/nhan-vien" method="post">

										<input type="hidden" name="maNV" value="<%=nv.getMaNV()%>">

										<%
										if (nv.isTrangThai()) {
										%>

										<button type="submit" name="action" value="disable"
											class="btn btn-delete"
											onclick="return confirm('Bạn có chắc muốn ngừng hoạt động nhân viên này?');">
											Xóa</button>

										<%
										} else {
										%>

										<button type="submit" name="action" value="enable"
											class="btn btn-restore">Khôi phục</button>

										<%
										}
										%>

									</form>

								</div>

							</td>

						</tr>

						<%
						}
						} else {
						%>

						<tr>
							<td colspan="9">Chưa có nhân viên nào.</td>
						</tr>

						<%
						}
						%>

					</tbody>

				</table>

			</div>

		</div>

	</div>

</body>
</html>
