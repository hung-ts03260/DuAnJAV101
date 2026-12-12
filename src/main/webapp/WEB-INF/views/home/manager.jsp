<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Trang Chủ Quản Lý</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 24px; background: #f8f9fa; }
        .container { max-width: 800px; margin: auto; background: #fff; padding: 24px; border-radius: 8px; box-shadow: 0 2px 6px rgba(0,0,0,0.08); }
        .menu { display: grid; grid-template-columns: repeat(2, 1fr); gap: 14px; margin-top: 20px; }
        .menu a { display: block; padding: 16px; background: #0d6efd; color: #fff; text-decoration: none; border-radius: 6px; font-weight: bold; text-align: center; }
        .menu a:hover { background: #0b5ed7; }
        .logout { margin-top: 20px; display: inline-block; color: #dc3545; text-decoration: none; font-weight: bold; }
    </style>
</head>
<body>
<div class="container">
    <h2>Khu Vực Quản Lý Cửa Hàng Giày Thể Thao</h2>
    <div class="menu">
        <a href="<%=request.getContextPath()%>/manager/danh-muc">Quản lý danh mục</a>
        <a href="<%=request.getContextPath()%>/manager/san-pham">Quản lý sản phẩm</a>
        <a href="<%=request.getContextPath()%>/manager/nhan-vien">Quản lý nhân viên</a>
        <a href="<%=request.getContextPath()%>/manager/hoa-don">Quản lý hóa đơn</a>
        <a href="<%=request.getContextPath()%>/manager/thong-ke" style="background:#198754;">Thống kê doanh thu &amp; Top bán chạy</a>
    </div>
    <a class="logout" href="<%=request.getContextPath()%>/dang-xuat">Đăng xuất</a>
</div>
</body>
</html>