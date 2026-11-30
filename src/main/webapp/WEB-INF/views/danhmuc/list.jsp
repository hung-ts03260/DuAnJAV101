
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List,entity.DanhMuc"%>

<%!
    // Hiển thị nội dung an toàn trong HTML
    private String esc(String s) {
        if (s == null)
            return "";

        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    List<DanhMuc> danhSach =
        (List<DanhMuc>) request.getAttribute("list");

    DanhMuc editDM =
        (DanhMuc) request.getAttribute("editDM");

    String context = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="vi">

<head>
<meta charset="UTF-8">
<title>Quản lý danh mục giày</title>

<style>
    * {
        box-sizing: border-box;
    }

    body {
        font-family: Arial, sans-serif;
        background: #f1f5f9;
        margin: 0;
        padding: 30px;
        color: #1e293b;
    }

    .container {
        max-width: 1100px;
        margin: auto;
    }

    h2 {
        color: #2563eb;
        text-align: center;
    }

    .card {
        background: white;
        padding: 25px;
        border-radius: 12px;
        margin-bottom: 22px;
        box-shadow: 0 3px 12px rgba(0, 0, 0, 0.06);
    }

    label {
        display: block;
        margin: 14px 0 6px;
        font-weight: bold;
    }

    input, textarea, select {
        width: 100%;
        padding: 11px;
        border: 1px solid #cbd5e1;
        border-radius: 6px;
        font: inherit;
    }

    .btn {
        display: inline-block;
        padding: 10px 16px;
        border: none;
        border-radius: 6px;
        text-decoration: none;
        color: white;
        cursor: pointer;
        background: #2563eb;
        font-size: 14px;
    }

    .btn:hover {
        opacity: 0.88;
    }

    .btn-green {
        background: #16a34a;
    }

    .btn-red {
        background: #dc2626;
    }

    .btn-gray {
        background: #64748b;
    }

    .actions {
        display: flex;
        gap: 8px;
        flex-wrap: wrap;
        margin-top: 18px;
    }

    .actions form {
        display: inline;
    }

    table {
        width: 100%;
        border-collapse: collapse;
    }

    th, td {
        padding: 12px;
        border-bottom: 1px solid #e2e8f0;
        text-align: left;
    }

    th {
        background: #eff6ff;
    }

    .error {
        color: #dc2626;
        font-weight: bold;
    }

    .table-wrap {
        overflow-x: auto;
    }
</style>

</head>

<body>

<div class="container">

    <h2>QUẢN LÝ DANH MỤC GIÀY</h2>

    <!-- FORM THÊM / SỬA DANH MỤC -->
    <div class="card">

        <h3>
            <%= editDM == null
                ? "Thêm danh mục"
                : "Cập nhật danh mục" %>
        </h3>

        <p class="error">
            <%= esc((String) request.getAttribute("message")) %>
        </p>

        <form action="<%= context %>/manager/danh-muc"
              method="post">

            <input type="hidden"
                   name="maDM"
                   value="<%= editDM != null
                       ? editDM.getMaDM()
                       : "" %>">

            <!-- TÊN DANH MỤC -->
            <label>Tên danh mục</label>

            <input type="text"
                   name="tenDM"
                   required
                   placeholder="Nhập tên danh mục"
                   value="<%= editDM != null
                       ? esc(editDM.getTenDM())
                       : "" %>">

            <!-- MÔ TẢ -->
            <label>Mô tả</label>

            <textarea name="moTa"
                      rows="3"
                      placeholder="Nhập mô tả"><%= editDM != null
                          ? esc(editDM.getMoTa())
                          : "" %></textarea>

            <!-- TRẠNG THÁI -->
            <label>Trạng thái</label>

            <select name="trangThai">

                <option value="true"
                    <%= editDM == null || editDM.isTrangThai()
                        ? "selected"
                        : "" %>>
                    Hoạt động
                </option>

                <option value="false"
                    <%= editDM != null && !editDM.isTrangThai()
                        ? "selected"
                        : "" %>>
                    Ngừng hoạt động
                </option>

            </select>

            <!-- NÚT THÊM / CẬP NHẬT -->
            <div class="actions">

                <% if (editDM == null) { %>

                    <button class="btn btn-green"
                            type="submit"
                            name="action"
                            value="create">
                        Thêm mới
                    </button>

                <% } else { %>

                    <button class="btn"
                            type="submit"
                            name="action"
                            value="update">
                        Cập nhật
                    </button>

                <% } %>

                <a class="btn btn-gray"
                   href="<%= context %>/manager/danh-muc">
                    Làm mới
                </a>

            </div>

        </form>

    </div>

    <!-- DANH SÁCH DANH MỤC -->
    <div class="card">

        <h3>Danh sách danh mục</h3>

        <div class="table-wrap">

            <table>

                <thead>
                    <tr>
                        <th>STT</th>
                        <th>Tên danh mục</th>
                        <th>Mô tả</th>
                        <th>Trạng thái</th>
                        <th>Thao tác</th>
                    </tr>
                </thead>

                <tbody>

                <%
                    if (danhSach != null && !danhSach.isEmpty()) {

                        int stt = 1;

                        for (DanhMuc dm : danhSach) {
                %>

                    <tr>

                        <!-- SỐ THỨ TỰ -->
                        <td><%= stt++ %></td>

                        <!-- TÊN DANH MỤC -->
                        <td>
                            <%= esc(dm.getTenDM()) %>
                        </td>

                        <!-- MÔ TẢ -->
                        <td>
                            <%= esc(dm.getMoTa()) %>
                        </td>

                        <!-- TRẠNG THÁI -->
                        <td>
                            <%= dm.isTrangThai()
                                ? "Hoạt động"
                                : "Ngừng hoạt động" %>
                        </td>

                        <!-- THAO TÁC -->
                        <td>

                            <div class="actions">

                                <!-- NÚT SỬA -->
                                <a class="btn"
                                   href="<%= context %>/manager/danh-muc?id=<%= dm.getMaDM() %>">
                                    Sửa
                                </a>

                                <!-- NÚT XÓA -->
                                <form
                                    action="<%= context %>/manager/danh-muc"
                                    method="post"
                                    onsubmit="return confirm('Bạn chắc chắn muốn xóa danh mục này?');">

                                    <input type="hidden"
                                           name="action"
                                           value="delete">

                                    <input type="hidden"
                                           name="maDM"
                                           value="<%= dm.getMaDM() %>">

                                    <button type="submit"
                                            class="btn btn-red">
                                        Xóa
                                    </button>

                                </form>

                            </div>

                        </td>

                    </tr>

                <%
                        } // Kết thúc vòng lặp for

                    } else {
                %>

                    <tr>
                        <td colspan="5">
                            Chưa có danh mục nào.
                        </td>
                    </tr>

                <%
                    } // Kết thúc if / else
                %>

                </tbody>

            </table>

        </div>

    </div>

    <!-- QUAY LẠI TRANG CHỦ -->
    <a class="btn btn-gray"
       href="<%= context %>/manager/trang-chu">
        Quay lại trang quản lý
    </a>

</div>

</body>
</html>
