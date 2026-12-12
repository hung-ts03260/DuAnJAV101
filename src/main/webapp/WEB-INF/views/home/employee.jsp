<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Trang nhân viên</title>
</head>
<body>
    <h2>TRANG CHỦ NHÂN VIÊN</h2>

    <p>Xin chào: ${sessionScope.user.tenDangNhap}</p>
    <p>Vai trò: ${sessionScope.user.vaiTro}</p>

    <p>Đăng nhập nhân viên thành công!</p>

    <p>
        <a href="${pageContext.request.contextPath}/ban-hang">Vào trang bán hàng tại quầy</a>
    </p>
    <p>
        <a href="${pageContext.request.contextPath}/dang-xuat">Đăng xuất</a>
    </p>
</body>
</html>