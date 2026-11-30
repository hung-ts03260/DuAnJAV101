
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="entity.SanPham" %>
<%@ page import="entity.DanhMuc" %>

<%
    List<SanPham> list = (List<SanPham>) request.getAttribute("list");
    List<DanhMuc> danhMucList = (List<DanhMuc>) request.getAttribute("danhMucList");
    SanPham editSP = (SanPham) request.getAttribute("editSP");

    if (list == null) list = new java.util.ArrayList<>();
    if (danhMucList == null) danhMucList = new java.util.ArrayList<>();

    boolean editing = editSP != null;
%>

<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<title>Quản lý sản phẩm</title>

<style>
* {
    box-sizing: border-box;
}

body {
    font-family: Arial, sans-serif;
    background: #f4f6f9;
    margin: 0;
    padding: 30px;
    color: #333;
}

.container {
    max-width: 1200px;
    margin: auto;
}

h1 {
    color: #1e3a8a;
    margin-bottom: 25px;
}

.form-box, .table-box {
    background: white;
    padding: 25px;
    border-radius: 10px;
    margin-bottom: 25px;
    box-shadow: 0 2px 10px rgba(0,0,0,0.06);
}

.form-grid {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 15px;
}

input, select {
    width: 100%;
    padding: 11px;
    border: 1px solid #ddd;
    border-radius: 6px;
    margin-top: 7px;
}

label {
    font-weight: bold;
}

button, .btn {
    display: inline-block;
    padding: 10px 16px;
    border: none;
    border-radius: 6px;
    color: white;
    cursor: pointer;
    text-decoration: none;
    margin-top: 15px;
}

.save {
    background: #2563eb;
}

.edit {
    background: #e59b18;
}

.delete {
    background: #dc2626;
}

.cancel {
    background: #64748b;
}

table {
    width: 100%;
    border-collapse: collapse;
}

th, td {
    border-bottom: 1px solid #eee;
    padding: 13px;
    text-align: left;
}

th {
    background: #eff4ff;
    color: #1e3a8a;
}

.product-image {
    width: 65px;
    height: 65px;
    object-fit: cover;
    border-radius: 6px;
}

.active {
    color: green;
    font-weight: bold;
}

.inactive {
    color: red;
    font-weight: bold;
}

.message {
    color: red;
    margin-bottom: 15px;
}

@media(max-width: 700px) {
    body {
        padding: 12px;
    }

    .form-grid {
        grid-template-columns: 1fr;
    }

    .table-box {
        overflow-x: auto;
    }
}
</style>
</head>

<body>
<div class="container">

    <h1>QUẢN LÝ SẢN PHẨM</h1>

    <p>
        <a href="<%= request.getContextPath() %>/manager/trang-chu">
            ← Quay lại trang quản lý
        </a>
    </p>

    <% if (request.getAttribute("message") != null) { %>
        <p class="message">
            <%= request.getAttribute("message") %>
        </p>
    <% } %>

    <!-- FORM THEM / SUA -->
    <div class="form-box">

        <h2><%= editing ? "Cập nhật sản phẩm" : "Thêm sản phẩm mới" %></h2>

        <form action="<%= request.getContextPath() %>/manager/san-pham"
              method="post">

            <input type="hidden" name="action"
                   value="<%= editing ? "update" : "create" %>">

            <input type="hidden" name="maSP"
                   value="<%= editing ? editSP.getMaSP() : 0 %>">

            <div class="form-grid">

                <div>
                    <label>Tên sản phẩm</label>
                    <input type="text" name="tenSP"
                           required
                           value="<%= editing ? editSP.getTenSP() : "" %>">
                </div>

                <div>
                    <label>Thương hiệu</label>
                    <input type="text" name="thuongHieu"
                           required
                           value="<%= editing ? editSP.getThuongHieu() : "" %>">
                </div>

                <div>
                    <label>Giá bán</label>
                    <input type="number" name="giaBan"
                           min="0" step="0.01" required
                           value="<%= editing ? editSP.getGiaBan() : "" %>">
                </div>

                <div>
                    <label>Đường dẫn hình ảnh</label>
                    <input type="text" name="hinhAnh"
                           required
                           value="<%= editing ? editSP.getHinhAnh() : "" %>">
                </div>

                <div>
                    <label>Danh mục</label>
                    <select name="maDM" required>
                        <option value="">-- Chọn danh mục --</option>

                        <% for (DanhMuc dm : danhMucList) { %>
                            <option value="<%= dm.getMaDM() %>"
                                <%= editing && editSP.getMaDM() == dm.getMaDM()
                                    ? "selected" : "" %>>
                                <%= dm.getTenDM() %>
                            </option>
                        <% } %>

                    </select>
                </div>

                <div>
                    <label>Trạng thái</label>
                    <select name="trangThai">
                        <option value="true"
                            <%= editing && editSP.isTrangThai() == false
                                ? "" : "selected" %>>
                            Đang kinh doanh
                        </option>

                        <option value="false"
                            <%= editing && !editSP.isTrangThai()
                                ? "selected" : "" %>>
                            Ngừng kinh doanh
                        </option>
                    </select>
                </div>

            </div>

            <button type="submit" class="save">
                <%= editing ? "Cập nhật sản phẩm" : "Thêm sản phẩm" %>
            </button>

            <% if (editing) { %>
                <a class="btn cancel"
                   href="<%= request.getContextPath() %>/manager/san-pham">
                    Hủy
                </a>
            <% } %>

        </form>
    </div>

    <!-- DANH SACH SAN PHAM -->
    <div class="table-box">

        <h2>Danh sách sản phẩm</h2>

        <table>
            <thead>
                <tr>
                    <th>Mã SP</th>
                    <th>Hình ảnh</th>
                    <th>Tên sản phẩm</th>
                    <th>Thương hiệu</th>
                    <th>Giá bán</th>
                    <th>Danh mục</th>
                    <th>Trạng thái</th>
                    <th>Thao tác</th>
                </tr>
            </thead>

            <tbody>

            <% for (SanPham sp : list) { %>

                <tr>
                    <td><%= sp.getMaSP() %></td>

                    <td>
                        <img class="product-image"
                             src="<%= sp.getHinhAnh() %>"
                             alt="Hình sản phẩm">
                    </td>

                    <td><%= sp.getTenSP() %></td>

                    <td><%= sp.getThuongHieu() %></td>

                    <td>
                        <%= sp.getGiaBan().toPlainString() %> VNĐ
                    </td>

                    <td>
                        <%
                            String tenDM = "Không xác định";

                            for (DanhMuc dm : danhMucList) {
                                if (dm.getMaDM() == sp.getMaDM()) {
                                    tenDM = dm.getTenDM();
                                    break;
                                }
                            }
                        %>
                        <%= tenDM %>
                    </td>

                    <td>
                        <% if (sp.isTrangThai()) { %>
                            <span class="active">Đang kinh doanh</span>
                        <% } else { %>
                            <span class="inactive">Ngừng kinh doanh</span>
                        <% } %>
                    </td>

                    <td>
                        <a class="btn edit"
                           href="<%= request.getContextPath() %>/manager/san-pham?id=<%= sp.getMaSP() %>">
                            Sửa
                        </a>

                        <% if (sp.isTrangThai()) { %>
                            <form action="<%= request.getContextPath() %>/manager/san-pham"
                                  method="post"
                                  onsubmit="return confirm('Bạn có chắc muốn ngừng kinh doanh sản phẩm này?');">

                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="maSP"
                                       value="<%= sp.getMaSP() %>">

                                <button type="submit" class="delete">
                                    Xóa
                                </button>
                            </form>
                        <% } %>
                    </td>
                </tr>

            <% } %>

            <% if (list.isEmpty()) { %>
                <tr>
                    <td colspan="8">Chưa có sản phẩm nào!</td>
                </tr>
            <% } %>

            </tbody>
        </table>

    </div>

</div>
</body>
</html>
