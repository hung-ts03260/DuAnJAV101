package dao;

import entity.SanPhamKichCo;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import util.JdbcUtil;

public class SanPhamKichCoDAO {

    private String resolveTenKichCo(ResultSet rs) throws Exception {
        ResultSetMetaData meta = rs.getMetaData();
        int count = meta.getColumnCount();
        for (int i = 1; i <= count; i++) {
            String col = meta.getColumnName(i);
            if ("TenKichCo".equalsIgnoreCase(col) || "SoSize".equalsIgnoreCase(col)
                    || "KichCo".equalsIgnoreCase(col) || "Size".equalsIgnoreCase(col)) {
                return rs.getString(i);
            }
        }
        // Cột thứ 8 là cột tên/số size của bảng KICH_CO (sau 6 cột của SAN_PHAM_KICH_CO và MaKichCo)
        return count >= 8 ? rs.getString(8) : "";
    }

    private SanPhamKichCo mapRow(ResultSet rs) throws Exception {
        SanPhamKichCo item = new SanPhamKichCo();
        item.setMaSPKC(rs.getInt("MaSPKC"));
        item.setMaSP(rs.getString("MaSP"));
        item.setMaKichCo(rs.getInt("MaKichCo"));
        item.setSoLuongTon(rs.getInt("SoLuongTon"));
        item.setNgayCapNhat(rs.getTimestamp("NgayCapNhat"));
        item.setTrangThai(rs.getBoolean("TrangThai"));
        item.setTenKichCo(resolveTenKichCo(rs));
        item.setTenSP(rs.getString("TenSP"));
        item.setGiaBan(rs.getDouble("GiaBan"));
        return item;
    }

    public int countAllRows() {
        String sql = "SELECT COUNT(*) FROM SAN_PHAM_KICH_CO";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public void seedDefaultStockIfEmpty(int defaultQty) {
        if (countAllRows() > 0) return;
        String sql = "INSERT INTO SAN_PHAM_KICH_CO (MaSP, MaKichCo, SoLuongTon, NgayCapNhat, TrangThai) "
                   + "SELECT sp.MaSP, kc.MaKichCo, ?, GETDATE(), 1 "
                   + "FROM SAN_PHAM sp CROSS JOIN KICH_CO kc "
                   + "WHERE NOT EXISTS (SELECT 1 FROM SAN_PHAM_KICH_CO x WHERE x.MaSP = sp.MaSP AND x.MaKichCo = kc.MaKichCo)";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, defaultQty);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public List<SanPhamKichCo> findAllAvailable() {
        List<SanPhamKichCo> list = new ArrayList<>();
        String sql = "SELECT spkc.MaSPKC, spkc.MaSP, spkc.MaKichCo, spkc.SoLuongTon, spkc.NgayCapNhat, spkc.TrangThai, "
                   + "kc.*, sp.TenSP, sp.GiaBan "
                   + "FROM SAN_PHAM_KICH_CO spkc "
                   + "JOIN KICH_CO kc ON spkc.MaKichCo = kc.MaKichCo "
                   + "JOIN SAN_PHAM sp ON spkc.MaSP = sp.MaSP "
                   + "WHERE sp.TrangThai = 1 AND spkc.SoLuongTon > 0 "
                   + "ORDER BY sp.MaSP ASC, spkc.MaKichCo ASC";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public SanPhamKichCo findById(int maSPKC) {
        String sql = "SELECT spkc.MaSPKC, spkc.MaSP, spkc.MaKichCo, spkc.SoLuongTon, spkc.NgayCapNhat, spkc.TrangThai, "
                   + "kc.*, sp.TenSP, sp.GiaBan "
                   + "FROM SAN_PHAM_KICH_CO spkc "
                   + "JOIN KICH_CO kc ON spkc.MaKichCo = kc.MaKichCo "
                   + "JOIN SAN_PHAM sp ON spkc.MaSP = sp.MaSP "
                   + "WHERE spkc.MaSPKC = ?";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maSPKC);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<SanPhamKichCo> findByMaSP(String maSP) {
        List<SanPhamKichCo> list = new ArrayList<>();
        String sql = "SELECT spkc.MaSPKC, spkc.MaSP, spkc.MaKichCo, spkc.SoLuongTon, spkc.NgayCapNhat, spkc.TrangThai, "
                   + "kc.*, sp.TenSP, sp.GiaBan "
                   + "FROM SAN_PHAM_KICH_CO spkc "
                   + "JOIN KICH_CO kc ON spkc.MaKichCo = kc.MaKichCo "
                   + "JOIN SAN_PHAM sp ON spkc.MaSP = sp.MaSP "
                   + "WHERE spkc.MaSP = ? "
                   + "ORDER BY spkc.MaKichCo ASC";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, maSP);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public Map<String, List<SanPhamKichCo>> getMapAllBySanPham() {
        Map<String, List<SanPhamKichCo>> map = new LinkedHashMap<>();
        String sql = "SELECT spkc.MaSPKC, spkc.MaSP, spkc.MaKichCo, spkc.SoLuongTon, spkc.NgayCapNhat, spkc.TrangThai, "
                   + "kc.*, sp.TenSP, sp.GiaBan "
                   + "FROM SAN_PHAM_KICH_CO spkc "
                   + "JOIN KICH_CO kc ON spkc.MaKichCo = kc.MaKichCo "
                   + "JOIN SAN_PHAM sp ON spkc.MaSP = sp.MaSP "
                   + "ORDER BY sp.MaSP ASC, spkc.MaKichCo ASC";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                SanPhamKichCo item = mapRow(rs);
                map.computeIfAbsent(item.getMaSP(), k -> new ArrayList<>()).add(item);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    public boolean upsertSoLuong(String maSP, int maKichCo, int soLuongTon) {
        String sql = "IF EXISTS (SELECT 1 FROM SAN_PHAM_KICH_CO WHERE MaSP = ? AND MaKichCo = ?) "
                   + "BEGIN "
                   + "    UPDATE SAN_PHAM_KICH_CO "
                   + "    SET SoLuongTon = ?, NgayCapNhat = GETDATE(), TrangThai = CASE WHEN ? > 0 THEN 1 ELSE 0 END "
                   + "    WHERE MaSP = ? AND MaKichCo = ? "
                   + "END "
                   + "ELSE "
                   + "BEGIN "
                   + "    INSERT INTO SAN_PHAM_KICH_CO (MaSP, MaKichCo, SoLuongTon, NgayCapNhat, TrangThai) "
                   + "    VALUES (?, ?, ?, GETDATE(), CASE WHEN ? > 0 THEN 1 ELSE 0 END) "
                   + "END";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, maSP);
            ps.setInt(2, maKichCo);
            ps.setInt(3, soLuongTon);
            ps.setInt(4, soLuongTon);
            ps.setString(5, maSP);
            ps.setInt(6, maKichCo);
            ps.setString(7, maSP);
            ps.setInt(8, maKichCo);
            ps.setInt(9, soLuongTon);
            ps.setInt(10, soLuongTon);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}