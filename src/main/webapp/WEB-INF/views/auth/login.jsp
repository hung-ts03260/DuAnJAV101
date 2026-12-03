<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng nhập - Quản lý bán giày</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #f2f4f7;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
        }

        .login-box {
            background: white;
            padding: 35px;
            width: 350px;
            max-width: 92%;
            border-radius: 10px;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }

        h2 {
            text-align: center;
            color: #2563eb;
        }

        label {
            display: block;
            margin-top: 15px;
            margin-bottom: 6px;
        }

        input {
            width: 100%;
            padding: 10px;
            border: 1px solid #ccc;
            border-radius: 5px;
        }

        button {
            width: 100%;
            padding: 12px;
            margin-top: 20px;
            background: #2563eb;
            color: white;
            border: none;
            border-radius: 5px;
            cursor: pointer;
        }

        button:hover {
            background: #1d4ed8;
        }

        .error {
            color: red;
            text-align: center;
            margin-top: 15px;
        }

        .forgot-password {
            text-align: center;
            margin-top: 15px;
        }

        .forgot-password a {
            color: #2563eb;
            text-decoration: none;
        }

        .forgot-password a:hover {
            text-decoration: underline;
        }

        .success {
            color: green;
            text-align: center;
            margin-top: 12px;
        }
    </style>
</head>

<body>

    <div class="login-box">

        <h2>ĐĂNG NHẬP</h2>

        <form action="${pageContext.request.contextPath}/dang-nhap"
              method="post">

            <label>Tên đăng nhập</label>

            <input type="text"
                   name="tenDangNhap"
                   placeholder="Nhập tên đăng nhập"
                   required>

            <label>Mật khẩu</label>

            <input type="password"
                   name="matKhau"
                   placeholder="Nhập mật khẩu"
                   required>

            <button type="submit">Đăng nhập</button>

        </form>

        <div class="error">
            ${message}
        </div>

        <!-- Chuc nang quen mat khau -->
        <div class="forgot-password">

            <a href="${pageContext.request.contextPath}/quen-mat-khau">
                Quên mật khẩu?
            </a>

        </div>

        <!-- Thong bao doi mat khau thanh cong -->
        <div class="success">

            ${param.reset == 'success'
                ? 'Đổi mật khẩu thành công. Vui lòng đăng nhập lại.'
                : ''}

        </div>

    </div>

</body>
</html>
