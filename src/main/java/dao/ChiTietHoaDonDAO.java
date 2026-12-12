package dao;

import entity.ChiTietHoaDon;
import util.JdbcUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class ChiTietHoaDonDAO {

    public List<ChiTietHoaDon> findByMaHD(int maHD) {
        List<ChiTietHoaDon> list = new ArrayList<>();
        String sql = """
            SELECT ct.MaCTHD, ct.MaHD, ct.MaSPKC, sp.TenSP, sp.ThuongHieu,
                   kc.KichCo, ct.SoLuong, ct.DonGia, ct.ThanhTien
            FROM CHI_TIET_HOA_DON ct
            JOIN SAN_PHAM_KICH_CO spkc ON ct.MaSPKC = spkc.MaSPKC
            JOIN SAN_PHAM sp ON spkc.MaSP = sp.MaSP
            JOIN KICH_CO kc ON spkc.MaKichCo = kc.MaKichCo
            WHERE ct.MaHD = ?
        """;
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maHD);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ChiTietHoaDon ct = new ChiTietHoaDon();
                    ct.setMaCTHD(rs.getInt("MaCTHD"));
                    ct.setMaHD(rs.getInt("MaHD"));
                    ct.setMaSPKC(rs.getInt("MaSPKC"));
                    ct.setTenSP(rs.getString("TenSP"));
                    ct.setThuongHieu(rs.getString("ThuongHieu"));
                    ct.setKichCo(rs.getInt("KichCo"));
                    ct.setSoLuong(rs.getInt("SoLuong"));
                    ct.setDonGia(rs.getBigDecimal("DonGia"));
                    ct.setThanhTien(rs.getBigDecimal("ThanhTien"));
                    list.add(ct);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}