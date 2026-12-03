<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đặt lại mật khẩu</title>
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
    </style>
</head>
<body>
<div class="auth-box">
    <h2>ĐẶT LẠI MẬT KHẨU</h2>
    <p>Vui lòng tạo mật khẩu mới. Liên kết xác minh trong phiên này chỉ có hiệu lực trong 5 phút.</p>
    <form action="${pageContext.request.contextPath}/dat-lai-mat-khau" method="post">
        <label for="matKhauMoi">Mật khẩu mới</label>
        <input id="matKhauMoi" type="password" name="matKhauMoi"
               placeholder="Ít nhất 6 ký tự" minlength="6" required autocomplete="new-password">
        <label for="xacNhanMatKhau">Xác nhận mật khẩu mới</label>
        <input id="xacNhanMatKhau" type="password" name="xacNhanMatKhau"
               placeholder="Nhập lại mật khẩu mới" minlength="6" required autocomplete="new-password">
        <button type="submit">Cập nhật mật khẩu</button>
    </form>
    <div class="message">${message}</div>
</div>
</body>
</html>
