package dao;

import entity.SanPham;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import util.JdbcUtil;

public class SanPhamDAO {

    private SanPham mapRow(ResultSet rs) throws Exception {
        SanPham sp = new SanPham();
        sp.setMaSP(rs.getString("MaSP"));
        sp.setTenSP(rs.getString("TenSP"));
        sp.setGiaBan(rs.getBigDecimal("GiaBan"));
        sp.setHinhAnh(rs.getString("HinhAnh"));
        sp.setMaDM(rs.getInt("MaDM"));
        sp.setTrangThai(rs.getBoolean("TrangThai"));
        return sp;
    }

    public List<SanPham> findAll() {
        return search(null, 0);
    }

    public List<SanPham> findAllActive() {
        List<SanPham> list = new ArrayList<>();
        String sql = "SELECT * FROM SAN_PHAM WHERE TrangThai = 1 ORDER BY MaSP ASC";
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

    public List<SanPham> search(String keyword, int maDM) {
        List<SanPham> list = new ArrayList<>();
        String kw = (keyword != null && !keyword.trim().isEmpty()) ? "%" + keyword.trim() + "%" : null;
        String sql = "SELECT * FROM SAN_PHAM "
                   + "WHERE (? IS NULL OR MaSP LIKE ? OR TenSP LIKE ?) "
                   + "AND (? <= 0 OR MaDM = ?) "
                   + "ORDER BY MaSP ASC";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (kw == null) {
                ps.setNull(1, Types.NVARCHAR);
                ps.setNull(2, Types.NVARCHAR);
                ps.setNull(3, Types.NVARCHAR);
            } else {
                ps.setString(1, kw);
                ps.setString(2, kw);
                ps.setString(3, kw);
            }
            ps.setInt(4, maDM);
            ps.setInt(5, maDM);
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

    public SanPham findById(String maSP) {
        String sql = "SELECT * FROM SAN_PHAM WHERE MaSP = ?";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, maSP);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public int create(SanPham sp) {
        String sql = "INSERT INTO SAN_PHAM (MaSP, TenSP, GiaBan, HinhAnh, MaDM, TrangThai) "
                   + "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, sp.getMaSP());
            ps.setString(2, sp.getTenSP());
            ps.setBigDecimal(3, sp.getGiaBan());
            ps.setString(4, sp.getHinhAnh());
            ps.setInt(5, sp.getMaDM());
            ps.setBoolean(6, sp.isTrangThai());
            return ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int update(SanPham sp) {
        String sql = "UPDATE SAN_PHAM SET TenSP = ?, GiaBan = ?, HinhAnh = ?, MaDM = ?, TrangThai = ? "
                   + "WHERE MaSP = ?";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, sp.getTenSP());
            ps.setBigDecimal(2, sp.getGiaBan());
            ps.setString(3, sp.getHinhAnh());
            ps.setInt(4, sp.getMaDM());
            ps.setBoolean(5, sp.isTrangThai());
            ps.setString(6, sp.getMaSP());
            return ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int delete(String maSP) {
        String sql = "UPDATE SAN_PHAM SET TrangThai = 0 WHERE MaSP = ?";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, maSP);
            return ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
}