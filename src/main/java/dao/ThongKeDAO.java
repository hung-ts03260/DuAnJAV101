package dao;

import entity.ThongKeDoanhThu;
import entity.ThongKeSanPham;
import util.JdbcUtil;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class ThongKeDAO {

    public List<ThongKeSanPham> getTop5BanChay(Date tuNgay, Date denNgay) {
        List<ThongKeSanPham> list = new ArrayList<>();
        String sql = """
            SELECT TOP 5
                sp.MaSP,
                sp.TenSP,
                dm.TenDM,
                sp.ThuongHieu,
                sp.HinhAnh,
                SUM(ct.SoLuong) AS TongSoLuong,
                SUM(ct.ThanhTien) AS TongDoanhThu
            FROM CHI_TIET_HOA_DON ct
            JOIN HOA_DON hd ON ct.MaHD = hd.MaHD
            JOIN SAN_PHAM_KICH_CO spkc ON ct.MaSPKC = spkc.MaSPKC
            JOIN SAN_PHAM sp ON spkc.MaSP = sp.MaSP
            JOIN DANH_MUC dm ON sp.MaDM = dm.MaDM
            WHERE hd.TrangThai = 1
              AND CAST(hd.NgayLap AS DATE) BETWEEN ? AND ?
            GROUP BY sp.MaSP, sp.TenSP, dm.TenDM, sp.ThuongHieu, sp.HinhAnh
            ORDER BY TongSoLuong DESC, TongDoanhThu DESC
        """;
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDate(1, tuNgay);
            ps.setDate(2, denNgay);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ThongKeSanPham item = new ThongKeSanPham();
                    item.setMaSP(rs.getString("MaSP"));
                    item.setTenSP(rs.getString("TenSP"));
                    item.setTenDM(rs.getString("TenDM"));
                    item.setThuongHieu(rs.getString("ThuongHieu"));
                    item.setHinhAnh(rs.getString("HinhAnh"));
                    item.setTongSoLuong(rs.getInt("TongSoLuong"));
                    item.setTongDoanhThu(rs.getBigDecimal("TongDoanhThu"));
                    list.add(item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<ThongKeDoanhThu> getDoanhThuTheoNgay(Date tuNgay, Date denNgay) {
        List<ThongKeDoanhThu> list = new ArrayList<>();
        String sql = """
            SELECT
                CAST(NgayLap AS DATE) AS Ngay,
                COUNT(MaHD) AS SoDonHang,
                SUM(TongTien) AS DoanhThu
            FROM HOA_DON
            WHERE TrangThai = 1
              AND CAST(NgayLap AS DATE) BETWEEN ? AND ?
            GROUP BY CAST(NgayLap AS DATE)
            ORDER BY Ngay ASC
        """;
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDate(1, tuNgay);
            ps.setDate(2, denNgay);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ThongKeDoanhThu item = new ThongKeDoanhThu();
                    item.setNgay(rs.getDate("Ngay"));
                    item.setSoDonHang(rs.getInt("SoDonHang"));
                    item.setDoanhThu(rs.getBigDecimal("DoanhThu"));
                    list.add(item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public Object[] getTongQuanKPI(Date tuNgay, Date denNgay) {
        String sql = """
            SELECT
                ISNULL(SUM(CASE WHEN TrangThai = 1 THEN TongTien ELSE 0 END), 0) AS TongDoanhThu,
                ISNULL(SUM(CASE WHEN TrangThai = 1 THEN 1 ELSE 0 END), 0) AS DonThanhCong,
                ISNULL(SUM(CASE WHEN TrangThai = 0 THEN 1 ELSE 0 END), 0) AS DonDaHuy
            FROM HOA_DON
            WHERE CAST(NgayLap AS DATE) BETWEEN ? AND ?
        """;
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDate(1, tuNgay);
            ps.setDate(2, denNgay);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new Object[]{
                        rs.getBigDecimal("TongDoanhThu"),
                        rs.getInt("DonThanhCong"),
                        rs.getInt("DonDaHuy")
                    };
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return new Object[]{BigDecimal.ZERO, 0, 0};
    }
}