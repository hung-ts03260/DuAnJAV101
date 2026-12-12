-- Lab 5 - 90 SAN PHAM DEMO (30 moi danh muc) + SO LUONG TON THEO SIZE
-- Dung cho SQL Server. Gia ban va hinh SVG chi de minh hoa trong bai lab.
-- Duoc phep chay lai, khong them trung bo san pham cua script nay.
-- KHONG xoa, khong tao lai database, khong xoa hoa don cu.
-- Yeu cau bang DANH_MUC co 3 ten: Giay bong da / Giay chay bo / Giay bong ro (co dau nhu phia duoi).

USE DuAnJava;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @Seed TABLE (
    TenDM NVARCHAR(100) NOT NULL,
    TenSP NVARCHAR(200) NOT NULL,
    ThuongHieu NVARCHAR(100) NOT NULL,
    GiaBan DECIMAL(18,2) NOT NULL,
    HinhAnh VARCHAR(255) NOT NULL
);

INSERT INTO @Seed (TenDM, TenSP, ThuongHieu, GiaBan, HinhAnh)
VALUES
(N'Giày bóng đá', N'Nike Mercurial Vapor', N'Nike', 1800000, 'images/products/football-01.svg'),
(N'Giày bóng đá', N'Adidas Predator Club', N'Adidas', 1500000, 'images/products/football-02.svg'),
(N'Giày bóng đá', N'Nike Phantom GX Academy (Demo 03)', N'Nike', 1850000, 'images/products/football-03.svg'),
(N'Giày bóng đá', N'Adidas Copa Pure Club (Demo 04)', N'Adidas', 1480000, 'images/products/football-04.svg'),
(N'Giày bóng đá', N'Puma Future Play (Demo 05)', N'Puma', 1690000, 'images/products/football-05.svg'),
(N'Giày bóng đá', N'Nike Tiempo Legend Club (Demo 06)', N'Nike', 1590000, 'images/products/football-06.svg'),
(N'Giày bóng đá', N'Mizuno Morelia Club (Demo 07)', N'Mizuno', 1490000, 'images/products/football-07.svg'),
(N'Giày bóng đá', N'Adidas X Crazyfast Club (Demo 08)', N'Adidas', 1780000, 'images/products/football-08.svg'),
(N'Giày bóng đá', N'Puma Ultra Play (Demo 09)', N'Puma', 1620000, 'images/products/football-09.svg'),
(N'Giày bóng đá', N'Nike Vapor Academy (Demo 10)', N'Nike', 1950000, 'images/products/football-10.svg'),
(N'Giày bóng đá', N'Adidas Predator League (Demo 11)', N'Adidas', 2150000, 'images/products/football-11.svg'),
(N'Giày bóng đá', N'New Balance Furon Team (Demo 12)', N'New Balance', 1790000, 'images/products/football-12.svg'),
(N'Giày bóng đá', N'Mizuno Monarcida Select (Demo 13)', N'Mizuno', 1720000, 'images/products/football-13.svg'),
(N'Giày bóng đá', N'Puma King Match (Demo 14)', N'Puma', 1900000, 'images/products/football-14.svg'),
(N'Giày bóng đá', N'Nike Phantom Luna Club (Demo 15)', N'Nike', 1540000, 'images/products/football-15.svg'),
(N'Giày bóng đá', N'Adidas F50 Club (Demo 16)', N'Adidas', 1740000, 'images/products/football-16.svg'),
(N'Giày bóng đá', N'Puma Future Match (Demo 17)', N'Puma', 2090000, 'images/products/football-17.svg'),
(N'Giày bóng đá', N'Nike Tiempo Academy (Demo 18)', N'Nike', 1890000, 'images/products/football-18.svg'),
(N'Giày bóng đá', N'Mizuno Morelia Neo Club (Demo 19)', N'Mizuno', 2250000, 'images/products/football-19.svg'),
(N'Giày bóng đá', N'Adidas Copa Gloro (Demo 20)', N'Adidas', 2390000, 'images/products/football-20.svg'),
(N'Giày bóng đá', N'Nike Hypervenom Club (Demo 21)', N'Nike', 1640000, 'images/products/football-21.svg'),
(N'Giày bóng đá', N'Puma Ultra Match (Demo 22)', N'Puma', 1980000, 'images/products/football-22.svg'),
(N'Giày bóng đá', N'New Balance Tekela Team (Demo 23)', N'New Balance', 1830000, 'images/products/football-23.svg'),
(N'Giày bóng đá', N'Adidas X Speedportal Club (Demo 24)', N'Adidas', 1770000, 'images/products/football-24.svg'),
(N'Giày bóng đá', N'Nike Legend Indoor (Demo 25)', N'Nike', 1520000, 'images/products/football-25.svg'),
(N'Giày bóng đá', N'Mizuno Rebula Select (Demo 26)', N'Mizuno', 2010000, 'images/products/football-26.svg'),
(N'Giày bóng đá', N'Puma King Indoor (Demo 27)', N'Puma', 1550000, 'images/products/football-27.svg'),
(N'Giày bóng đá', N'Adidas Predator Indoor (Demo 28)', N'Adidas', 1880000, 'images/products/football-28.svg'),
(N'Giày bóng đá', N'Nike Mercurial Academy (Demo 29)', N'Nike', 2290000, 'images/products/football-29.svg'),
(N'Giày bóng đá', N'Puma Future Indoor (Demo 30)', N'Puma', 1710000, 'images/products/football-30.svg'),
(N'Giày chạy bộ', N'Nike Pegasus', N'Nike', 2200000, 'images/products/running-01.svg'),
(N'Giày chạy bộ', N'Adidas Duramo', N'Adidas', 1200000, 'images/products/running-02.svg'),
(N'Giày chạy bộ', N'Asics Gel Contend (Demo 03)', N'Asics', 1750000, 'images/products/running-03.svg'),
(N'Giày chạy bộ', N'Nike Revolution (Demo 04)', N'Nike', 1450000, 'images/products/running-04.svg'),
(N'Giày chạy bộ', N'Adidas Runfalcon (Demo 05)', N'Adidas', 1390000, 'images/products/running-05.svg'),
(N'Giày chạy bộ', N'New Balance Fresh Foam (Demo 06)', N'New Balance', 2450000, 'images/products/running-06.svg'),
(N'Giày chạy bộ', N'Puma Velocity Nitro (Demo 07)', N'Puma', 2350000, 'images/products/running-07.svg'),
(N'Giày chạy bộ', N'Asics Gel Excite (Demo 08)', N'Asics', 2050000, 'images/products/running-08.svg'),
(N'Giày chạy bộ', N'Nike Downshifter (Demo 09)', N'Nike', 1650000, 'images/products/running-09.svg'),
(N'Giày chạy bộ', N'Adidas Galaxy Runner (Demo 10)', N'Adidas', 1690000, 'images/products/running-10.svg'),
(N'Giày chạy bộ', N'New Balance 520 (Demo 11)', N'New Balance', 1590000, 'images/products/running-11.svg'),
(N'Giày chạy bộ', N'Puma Flyer Runner (Demo 12)', N'Puma', 1490000, 'images/products/running-12.svg'),
(N'Giày chạy bộ', N'Mizuno Wave Rider (Demo 13)', N'Mizuno', 2750000, 'images/products/running-13.svg'),
(N'Giày chạy bộ', N'Asics Gel Pulse (Demo 14)', N'Asics', 2300000, 'images/products/running-14.svg'),
(N'Giày chạy bộ', N'Nike Winflo (Demo 15)', N'Nike', 2400000, 'images/products/running-15.svg'),
(N'Giày chạy bộ', N'Adidas Solar Glide (Demo 16)', N'Adidas', 2800000, 'images/products/running-16.svg'),
(N'Giày chạy bộ', N'Puma Electrify Nitro (Demo 17)', N'Puma', 2250000, 'images/products/running-17.svg'),
(N'Giày chạy bộ', N'New Balance Arishi (Demo 18)', N'New Balance', 1880000, 'images/products/running-18.svg'),
(N'Giày chạy bộ', N'Mizuno Wave Inspire (Demo 19)', N'Mizuno', 2950000, 'images/products/running-19.svg'),
(N'Giày chạy bộ', N'Asics Novablast (Demo 20)', N'Asics', 3100000, 'images/products/running-20.svg'),
(N'Giày chạy bộ', N'Nike Infinity Run (Demo 21)', N'Nike', 3200000, 'images/products/running-21.svg'),
(N'Giày chạy bộ', N'Adidas Adizero SL (Demo 22)', N'Adidas', 2600000, 'images/products/running-22.svg'),
(N'Giày chạy bộ', N'Puma Deviate Nitro (Demo 23)', N'Puma', 3450000, 'images/products/running-23.svg'),
(N'Giày chạy bộ', N'New Balance 880 (Demo 24)', N'New Balance', 2900000, 'images/products/running-24.svg'),
(N'Giày chạy bộ', N'Asics Gel Nimbus (Demo 25)', N'Asics', 3600000, 'images/products/running-25.svg'),
(N'Giày chạy bộ', N'Nike Vomero (Demo 26)', N'Nike', 3300000, 'images/products/running-26.svg'),
(N'Giày chạy bộ', N'Adidas Supernova Rise (Demo 27)', N'Adidas', 3100000, 'images/products/running-27.svg'),
(N'Giày chạy bộ', N'Mizuno Wave Sky (Demo 28)', N'Mizuno', 3400000, 'images/products/running-28.svg'),
(N'Giày chạy bộ', N'New Balance 1080 (Demo 29)', N'New Balance', 3750000, 'images/products/running-29.svg'),
(N'Giày chạy bộ', N'Puma ForeverRun (Demo 30)', N'Puma', 3000000, 'images/products/running-30.svg'),
(N'Giày bóng rổ', N'Nike Precision', N'Nike', 1900000, 'images/products/basketball-01.svg'),
(N'Giày bóng rổ', N'UA Lockdown', N'Under Armour', 1600000, 'images/products/basketball-02.svg'),
(N'Giày bóng rổ', N'Nike Giannis Immortality (Demo 03)', N'Nike', 2100000, 'images/products/basketball-03.svg'),
(N'Giày bóng rổ', N'Adidas Own The Game (Demo 04)', N'Adidas', 1700000, 'images/products/basketball-04.svg'),
(N'Giày bóng rổ', N'Under Armour Jet (Demo 05)', N'Under Armour', 1750000, 'images/products/basketball-05.svg'),
(N'Giày bóng rổ', N'Nike LeBron Witness (Demo 06)', N'Nike', 2650000, 'images/products/basketball-06.svg'),
(N'Giày bóng rổ', N'Jordan One Take (Demo 07)', N'Jordan', 2500000, 'images/products/basketball-07.svg'),
(N'Giày bóng rổ', N'Adidas Dame Certified (Demo 08)', N'Adidas', 2250000, 'images/products/basketball-08.svg'),
(N'Giày bóng rổ', N'Puma Playmaker Pro (Demo 09)', N'Puma', 1900000, 'images/products/basketball-09.svg'),
(N'Giày bóng rổ', N'Anta Shock Wave (Demo 10)', N'Anta', 2050000, 'images/products/basketball-10.svg'),
(N'Giày bóng rổ', N'Nike KD Trey (Demo 11)', N'Nike', 2700000, 'images/products/basketball-11.svg'),
(N'Giày bóng rổ', N'Adidas Harden Stepback (Demo 12)', N'Adidas', 2350000, 'images/products/basketball-12.svg'),
(N'Giày bóng rổ', N'Jordan Zoom Separate (Demo 13)', N'Jordan', 2450000, 'images/products/basketball-13.svg'),
(N'Giày bóng rổ', N'Under Armour Spawn (Demo 14)', N'Under Armour', 2200000, 'images/products/basketball-14.svg'),
(N'Giày bóng rổ', N'Puma Court Rider (Demo 15)', N'Puma', 2100000, 'images/products/basketball-15.svg'),
(N'Giày bóng rổ', N'Anta KT Light (Demo 16)', N'Anta', 2600000, 'images/products/basketball-16.svg'),
(N'Giày bóng rổ', N'Nike Air Max Impact (Demo 17)', N'Nike', 2300000, 'images/products/basketball-17.svg'),
(N'Giày bóng rổ', N'Adidas D.O.N. Issue (Demo 18)', N'Adidas', 2800000, 'images/products/basketball-18.svg'),
(N'Giày bóng rổ', N'Jordan Luka Team (Demo 19)', N'Jordan', 2950000, 'images/products/basketball-19.svg'),
(N'Giày bóng rổ', N'Under Armour Curry Team (Demo 20)', N'Under Armour', 3100000, 'images/products/basketball-20.svg'),
(N'Giày bóng rổ', N'Puma All-Pro Nitro (Demo 21)', N'Puma', 3400000, 'images/products/basketball-21.svg'),
(N'Giày bóng rổ', N'Anta GH Team (Demo 22)', N'Anta', 2300000, 'images/products/basketball-22.svg'),
(N'Giày bóng rổ', N'Nike G.T. Cut Academy (Demo 23)', N'Nike', 2750000, 'images/products/basketball-23.svg'),
(N'Giày bóng rổ', N'Adidas Trae Unlimited (Demo 24)', N'Adidas', 2150000, 'images/products/basketball-24.svg'),
(N'Giày bóng rổ', N'Jordan Zion Team (Demo 25)', N'Jordan', 2400000, 'images/products/basketball-25.svg'),
(N'Giày bóng rổ', N'Under Armour HOVR Havoc (Demo 26)', N'Under Armour', 2550000, 'images/products/basketball-26.svg'),
(N'Giày bóng rổ', N'Puma Scoot Team (Demo 27)', N'Puma', 2350000, 'images/products/basketball-27.svg'),
(N'Giày bóng rổ', N'Anta Flash Edge (Demo 28)', N'Anta', 2200000, 'images/products/basketball-28.svg'),
(N'Giày bóng rổ', N'Nike G.T. Hustle (Demo 29)', N'Nike', 3650000, 'images/products/basketball-29.svg'),
(N'Giày bóng rổ', N'Adidas Exhibit Select (Demo 30)', N'Adidas', 1950000, 'images/products/basketball-30.svg');

-- Kiểm tra tên danh mục trước khi sửa bất kỳ dữ liệu nào.
IF EXISTS (
    SELECT 1 FROM (SELECT DISTINCT TenDM FROM @Seed) s
    WHERE NOT EXISTS (SELECT 1 FROM DANH_MUC dm WHERE dm.TenDM = s.TenDM)
)
BEGIN
    THROW 50011, 'Thieu danh muc Giay bong da / Giay chay bo / Giay bong ro', 1;
END;

BEGIN TRANSACTION;

-- Giữ nguyên 6 sản phẩm hiện có (khớp theo danh mục và tên); chỉ thêm mẫu còn thiếu.
INSERT INTO SAN_PHAM (TenSP, MaDM, ThuongHieu, GiaBan, HinhAnh, TrangThai)
SELECT s.TenSP, dm.MaDM, s.ThuongHieu, s.GiaBan, s.HinhAnh, 1
FROM @Seed s
JOIN DANH_MUC dm ON dm.TenDM = s.TenDM
WHERE NOT EXISTS (
    SELECT 1 FROM SAN_PHAM sp
    WHERE sp.MaDM = dm.MaDM AND sp.TenSP = s.TenSP
);

-- Với 6 ảnh JPG demo ban đầu (không có tệp ảnh), gắn lại đường dẫn ảnh SVG.
-- Không thay thế ảnh tùy chỉnh nếu người dùng đã đổi sang ảnh khác.
UPDATE sp
SET sp.HinhAnh = s.HinhAnh
FROM SAN_PHAM sp
JOIN DANH_MUC dm ON dm.MaDM = sp.MaDM
JOIN @Seed s ON s.TenDM = dm.TenDM AND s.TenSP = sp.TenSP
WHERE sp.HinhAnh IN (
    'mercurial.jpg', 'predator.jpg', 'pegasus.jpg', 'duramo.jpg', 'precision.jpg', 'lockdown.jpg'
);

-- Thêm size 39-43 nếu trước đó chưa có (không làm mất size cũ).
INSERT INTO KICH_CO (KichCo, TrangThai)
SELECT k.KichCo, 1
FROM (VALUES (39),(40),(41),(42),(43)) k(KichCo)
WHERE NOT EXISTS (SELECT 1 FROM KICH_CO old WHERE old.KichCo = k.KichCo);

-- Sinh tồn kho demo cho các cặp sản phẩm-size đang thiếu.
-- Giữ nguyên số lượng tồn cũ và không tạo trùng UNIQUE(MaSP, MaKichCo).
INSERT INTO SAN_PHAM_KICH_CO (MaSP, MaKichCo, SoLuongTon, NgayCapNhat, TrangThai)
SELECT sp.MaSP, kc.MaKichCo,
       5 + ((sp.MaSP * 7 + kc.KichCo * 3) % 16), GETDATE(), 1
FROM @Seed s
JOIN DANH_MUC dm ON dm.TenDM = s.TenDM
JOIN SAN_PHAM sp ON sp.TenSP = s.TenSP AND sp.MaDM = dm.MaDM
CROSS JOIN KICH_CO kc
WHERE kc.KichCo BETWEEN 39 AND 43
  AND NOT EXISTS (
      SELECT 1 FROM SAN_PHAM_KICH_CO old
      WHERE old.MaSP = sp.MaSP AND old.MaKichCo = kc.MaKichCo
  );

COMMIT TRANSACTION;

-- Đếm kết quả: từng danh mục chính sẽ có 30 sản phẩm trong DB như dữ liệu ban đầu.
SELECT dm.MaDM, dm.TenDM, COUNT(sp.MaSP) AS SoSanPham
FROM DANH_MUC dm
LEFT JOIN SAN_PHAM sp ON sp.MaDM = dm.MaDM
WHERE dm.TenDM IN (N'Giày bóng đá', N'Giày chạy bộ', N'Giày bóng rổ')
GROUP BY dm.MaDM, dm.TenDM
ORDER BY dm.MaDM;

SELECT COUNT(*) AS TongSanPhamTrong3DanhMuc
FROM SAN_PHAM sp
JOIN DANH_MUC dm ON dm.MaDM = sp.MaDM
WHERE dm.TenDM IN (N'Giày bóng đá', N'Giày chạy bộ', N'Giày bóng rổ');

BEGIN TRANSACTION;

-- Đổi tài khoản nhân viên trước
UPDATE TAI_KHOAN
Set TenDangNhap = 'duy',
	MatKhau = 'duy@123'
WHERE MaTK = 2;

-- Đổi tài khoản quản lý
UPDATE TAI_KHOAN
SET MatKhau = 'hung@123'
WHERE MaTK = 1;

COMMIT TRANSACTION;

-- Kiểm tra kết quả
SELECT MaTK, TenDangNhap, VaiTro, TrangThai, MaNV
FROM TAI_KHOAN
ORDER BY MaTK;
