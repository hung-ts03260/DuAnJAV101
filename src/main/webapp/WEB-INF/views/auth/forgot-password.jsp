<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quên mật khẩu</title>
    <style>
        * { box-sizing: border-box; }
        body { font-family: Arial, sans-serif; background: #f2f4f7; display: flex;
               justify-content: center; align-items: center; min-height: 100vh; margin: 0; }
        .auth-box { background: white; padding: 35px; width: 380px; max-width: calc(100% - 32px);
                    border-radius: 12px; box-shadow: 0 4px 18px rgba(0,0,0,.10); }
        h2 { text-align: center; color: #2563eb; margin-top: 0; }
        p { color: #64748b; line-height: 1.5; font-size: 14px; }
        label { display: block; margin: 16px 0 6px; font-weight: 600; }
        input { width: 100%; padding: 11px; border: 1px solid #cbd5e1; border-radius: 6px; }
        button { width: 100%; padding: 12px; margin-top: 22px; background: #2563eb;
                 color: white; border: 0; border-radius: 6px; cursor: pointer; font-weight: 600; }
        button:hover { background: #1d4ed8; }
        .message { color: #dc2626; text-align: center; margin-top: 14px; font-size: 14px; }
        .back { display: block; text-align: center; margin-top: 18px; color: #2563eb; text-decoration: none; }
    </style>
</head>
<body>
<div class="auth-box">
    <h2>QUÊN MẬT KHẨU</h2>
    <p>Nhập tên đăng nhập và số điện thoại đã đăng ký với tài khoản nhân viên để xác minh.</p>
    <form action="${pageContext.request.contextPath}/quen-mat-khau" method="post">
        <label for="tenDangNhap">Tên đăng nhập</label>
        <input id="tenDangNhap" type="text" name="tenDangNhap"
               placeholder="Nhập tên đăng nhập" required maxlength="50">
        <label for="soDienThoai">Số điện thoại đăng ký</label>
        <input id="soDienThoai" type="tel" name="soDienThoai"
               placeholder="Nhập số điện thoại" required maxlength="15">
        <button type="submit">Xác minh tài khoản</button>
    </form>
    <div class="message">${message}</div>
    <a class="back" href="${pageContext.request.contextPath}/dang-nhap">Quay lại đăng nhập</a>
</div>
</body>
</html>
