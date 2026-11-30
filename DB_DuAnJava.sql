CREATE DATABASE DuAnJava
USE DuAnJava;

-- 1. NHAN_VIEN (bang cha cua TAI_KHOAN va HOA_DON)
CREATE TABLE NHAN_VIEN (
    MaNV INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    HoTen NVARCHAR(100) NOT NULL,
    GioiTinh BIT NOT NULL,                 -- 1: Nam, 0: Nu (quy uoc minh hoa)
    NgaySinh DATE NOT NULL,
    SoDienThoai VARCHAR(15) NOT NULL,
    DiaChi NVARCHAR(255) NOT NULL,
    TrangThai BIT NOT NULL DEFAULT 1
);

-- 2. TAI_KHOAN: moi nhan vien toi da mot tai khoan
CREATE TABLE TAI_KHOAN (
    MaTK INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TenDangNhap VARCHAR(50) NOT NULL UNIQUE,
    MatKhau VARCHAR(500) NOT NULL,
    VaiTro VARCHAR(20) NOT NULL,
    TrangThai BIT NOT NULL DEFAULT 1,
    MaNV INT NOT NULL UNIQUE,
    CONSTRAINT FK_TK_NV FOREIGN KEY (MaNV) REFERENCES NHAN_VIEN(MaNV),
    CONSTRAINT CK_TK_VaiTro CHECK (VaiTro IN ('NHAN_VIEN', 'QUAN_LY'))
);

-- 3. DANH_MUC
CREATE TABLE DANH_MUC (
    MaDM INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TenDM NVARCHAR(100) NOT NULL,
    MoTa NVARCHAR(255) NOT NULL,
    NgayTao DATE NOT NULL,
    TrangThai BIT NOT NULL DEFAULT 1
);

-- 4. SAN_PHAM: mot danh muc co nhieu san pham
CREATE TABLE SAN_PHAM (
    MaSP INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    TenSP NVARCHAR(200) NOT NULL,
    MaDM INT NOT NULL,
    ThuongHieu NVARCHAR(100) NOT NULL,
    GiaBan DECIMAL(18,2) NOT NULL,
    HinhAnh VARCHAR(255) NOT NULL,
    TrangThai BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_SP_DM FOREIGN KEY (MaDM) REFERENCES DANH_MUC(MaDM),
    CONSTRAINT CK_SP_GiaBan CHECK (GiaBan >= 0)
);

-- 5. KICH_CO: danh sach size dung chung
CREATE TABLE KICH_CO (
    MaKichCo INT IDENTITY(1,1) PRIMARY KEY,
    KichCo INT NOT NULL UNIQUE CHECK (KichCo > 0),
    TrangThai BIT NOT NULL DEFAULT 1
);

-- 6. SAN_PHAM_KICH_CO: bien the giay va ton kho
CREATE TABLE SAN_PHAM_KICH_CO (
    MaSPKC INT IDENTITY(1,1) PRIMARY KEY,
    MaSP INT NOT NULL REFERENCES SAN_PHAM(MaSP),
    MaKichCo INT NOT NULL REFERENCES KICH_CO(MaKichCo),
    SoLuongTon INT NOT NULL DEFAULT 0 CHECK (SoLuongTon >= 0),
    NgayCapNhat DATETIME NOT NULL DEFAULT GETDATE(),
    TrangThai BIT NOT NULL DEFAULT 1,
    CONSTRAINT UQ_SPKC UNIQUE (MaSP, MaKichCo)
);

-- 7. HOA_DON: mot nhan vien lap duoc nhieu hoa don
CREATE TABLE HOA_DON (
    MaHD INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaNV INT NOT NULL,
    NgayLap DATETIME NOT NULL,
    TongTien DECIMAL(18,2) NOT NULL,
    TienKhachDua DECIMAL(18,2) NOT NULL,
    TienThua DECIMAL(18,2) NOT NULL,
    TrangThai BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_HD_NV FOREIGN KEY (MaNV) REFERENCES NHAN_VIEN(MaNV),
    CONSTRAINT CK_HD_TongTien CHECK (TongTien >= 0),
    CONSTRAINT CK_HD_TienKhachDua CHECK (TienKhachDua >= 0),
    CONSTRAINT CK_HD_TienThua CHECK (TienThua >= 0),
    CONSTRAINT CK_HD_ThanhToan CHECK (TrangThai = 0 OR (TienKhachDua >= TongTien AND TienThua = TienKhachDua - TongTien))
);

-- 8. CHI_TIET_HOA_DON: luu bien the giay da ban
CREATE TABLE CHI_TIET_HOA_DON (
    MaCTHD INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    MaHD INT NOT NULL,
    MaSPKC INT NOT NULL,
    SoLuong INT NOT NULL,
    DonGia DECIMAL(18,2) NOT NULL,
    ThanhTien DECIMAL(18,2) NOT NULL,
    CONSTRAINT FK_CTHD_HD FOREIGN KEY (MaHD) REFERENCES HOA_DON(MaHD),
    CONSTRAINT FK_CTHD_KC FOREIGN KEY (MaSPKC) REFERENCES SAN_PHAM_KICH_CO(MaSPKC),
    CONSTRAINT UQ_CTHD_HD_KC UNIQUE (MaHD, MaSPKC),
    CONSTRAINT CK_CTHD_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CK_CTHD_DonGia CHECK (DonGia >= 0),
    CONSTRAINT CK_CTHD_ThanhTien CHECK (ThanhTien = SoLuong * DonGia)
);
SELECT * FROM DANH_MUC;


INSERT INTO NHAN_VIEN
(HoTen, GioiTinh, NgaySinh, SoDienThoai, DiaChi, TrangThai)
VALUES
(N'Trần Đình Hùng', 1, '2009-04-10', '0814840004', N'TP.HCM', 1),
(N'Nguyễn Khánh Duy', 1, '2009-09-18', '0903333444', N'TP.HCM', 1);


-- 2. THEM TAI KHOAN
-- Mat khau da duoc bam PBKDF2
INSERT INTO TAI_KHOAN
(TenDangNhap, MatKhau, VaiTro, TrangThai, MaNV)
VALUES
('admin',
 'abc@123',
 'QUAN_LY', 1, 1),

('hung',
 'hung123',
 'NHAN_VIEN', 1, 2);


-- 3. THEM DANH MUC
INSERT INTO DANH_MUC
(TenDM, MoTa, NgayTao, TrangThai)
VALUES
(N'Giày bóng đá', N'Giày dành cho bóng đá', GETDATE(), 1),
(N'Giày chạy bộ', N'Giày dành cho chạy bộ', GETDATE(), 1),
(N'Giày bóng rổ', N'Giày dành cho bóng rổ', GETDATE(), 1);


-- 4. THEM SAN PHAM
INSERT INTO SAN_PHAM
(TenSP, MaDM, ThuongHieu, GiaBan, HinhAnh, TrangThai)
VALUES
(N'Nike Mercurial Vapor', 2, N'Nike', 1800000, 'mercurial.jpg', 1),
(N'Adidas Predator Club', 2, N'Adidas', 1500000, 'predator.jpg', 1),
(N'Nike Pegasus', 3, N'Nike', 2200000, 'pegasus.jpg', 1),
(N'Adidas Duramo', 3, N'Adidas', 1200000, 'duramo.jpg', 1),
(N'Nike Precision', 4, N'Nike', 1900000, 'precision.jpg', 1),
(N'UA Lockdown', 4, N'Under Armour', 1600000, 'lockdown.jpg', 1);

-- 5. THEM KICH CO
INSERT INTO KICH_CO
(KichCo, TrangThai)
VALUES
(39, 1),
(40, 1),
(41, 1),
(42, 1),
(43, 1);
-- 6. THEM SAN PHAM THEO KICH CO
INSERT INTO SAN_PHAM_KICH_CO
(MaSP, MaKichCo, SoLuongTon, NgayCapNhat, TrangThai)
VALUES
(6, 2, 10, GETDATE(), 1),
(6, 3, 8, GETDATE(), 1),
(7, 2, 7, GETDATE(), 1),
(7, 4, 6, GETDATE(), 1),
(8, 1, 8, GETDATE(), 1),
(8, 2, 10, GETDATE(), 1),
(9, 3, 12, GETDATE(), 1),
(9, 4, 5, GETDATE(), 1),
(10, 4, 9, GETDATE(), 1),
(10, 5, 5, GETDATE(), 1),
(11, 3, 7, GETDATE(), 1),
(11, 4, 6, GETDATE(), 1);
-- 7. THEM HOA DON
INSERT INTO HOA_DON
(MaNV, NgayLap, TongTien, TienKhachDua, TienThua, TrangThai)
VALUES
(2, GETDATE(), 4000000, 4500000, 500000, 1),
(2, GETDATE(), 1800000, 2000000, 200000, 1);
-- 8. THEM CHI TIET HOA DON
INSERT INTO CHI_TIET_HOA_DON
(MaHD, MaSPKC, SoLuong, DonGia, ThanhTien)
VALUES
(1, 4, 1, 1800000, 1800000),
(1, 9, 1, 2200000, 2200000),
(2, 4, 1, 1800000, 1800000);

SELECT*FROM SAN_PHAM;
SELECT*FROM TAI_KHOAN;
SELECT*FROM KICH_CO;
SELECT*FROM HOA_DON;
SELECT*FROM SAN_PHAM_KICH_CO;
SELECT*FROM CHI_TIET_HOA_DON;
SELECT*FROM NHAN_VIEN;
SELECT*FROM DANH_MUC;