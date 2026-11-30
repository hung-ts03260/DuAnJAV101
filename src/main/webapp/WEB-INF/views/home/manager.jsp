
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Trang quản lý</title>
</head>
<body>
    <h2>TRANG CHỦ QUẢN LÝ</h2>

    <p>Xin chào: ${sessionScope.user.tenDangNhap}</p>
    <p>Vai trò: ${sessionScope.user.vaiTro}</p>

    <a href="${pageContext.request.contextPath}/manager/danh-muc">
        Quản lý danh mục
    </a>

    <p>
        <a href="${pageContext.request.contextPath}/dang-xuat">
            Đăng xuất
        </a>
    </p>
</body>
</html>
