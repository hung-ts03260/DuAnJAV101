
package dao;

import java.sql.Connection;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import entity.TaiKhoan;
import util.JdbcUtil;

public class TaiKhoanDAO implements CrudDAO<TaiKhoan, Integer> {

    // Them tai khoan
    @Override
    public int create(TaiKhoan entity) {
        String sql = "INSERT INTO TAI_KHOAN "
                + "(TenDangNhap, MatKhau, VaiTro, TrangThai, MaNV) "
                + "VALUES (?, ?, ?, ?, ?)";

        try {
            return JdbcUtil.executeUpdate(
                    sql,
                    entity.getTenDangNhap(),
                    entity.getMatKhau(),
                    entity.getVaiTro(),
                    entity.isTrangThai(),
                    entity.getMaNV()
            );
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // Cap nhat tai khoan
    @Override
    public int update(TaiKhoan entity) {
        String sql = "UPDATE TAI_KHOAN SET TenDangNhap = ?, "
                + "MatKhau = ?, VaiTro = ?, TrangThai = ?, "
                + "MaNV = ? WHERE MaTK = ?";

        try {
            return JdbcUtil.executeUpdate(
                    sql,
                    entity.getTenDangNhap(),
                    entity.getMatKhau(),
                    entity.getVaiTro(),
                    entity.isTrangThai(),
                    entity.getMaNV(),
                    entity.getMaTK()
            );
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // Xoa tai khoan
    @Override
    public int delete(Integer id) {
        String sql = "DELETE FROM TAI_KHOAN WHERE MaTK = ?";

        try {
            return JdbcUtil.executeUpdate(sql, id);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // Tim tai khoan theo ten dang nhap
    public TaiKhoan findByTenDangNhap(String tenDangNhap) {

        String sql = "SELECT * FROM TAI_KHOAN WHERE TenDangNhap = ?";

        try (Connection conn = JdbcUtil.getConnection();
             ResultSet rs = JdbcUtil.executeQuery(
                     conn, sql, tenDangNhap)) {

            if (rs.next()) {
                return new TaiKhoan(
                        rs.getInt("MaTK"),
                        rs.getString("TenDangNhap"),
                        rs.getString("MatKhau"),
                        rs.getString("VaiTro"),
                        rs.getBoolean("TrangThai"),
                        rs.getInt("MaNV")
                );
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return null;
    }

    // ==========================================
    // CHUC NANG QUEN MAT KHAU
    // ==========================================

    // Xac minh tai khoan bang ten dang nhap va so dien thoai
    public boolean verifyRecoveryInfo(
            String tenDangNhap,
            String soDienThoai) {

        String sql = "SELECT COUNT(*) FROM TAI_KHOAN tk "
                + "INNER JOIN NHAN_VIEN nv "
                + "ON tk.MaNV = nv.MaNV "
                + "WHERE tk.TenDangNhap = ? "
                + "AND nv.SoDienThoai = ? "
                + "AND tk.TrangThai = 1 "
                + "AND nv.TrangThai = 1";

        try (Connection conn = JdbcUtil.getConnection();
             ResultSet rs = JdbcUtil.executeQuery(
                     conn, sql, tenDangNhap, soDienThoai)) {

            return rs.next() && rs.getInt(1) > 0;

        } catch (Exception e) {
            e.printStackTrace();
        }

        return false;
    }

    // Cap nhat mat khau moi
    public int updatePassword(
            String tenDangNhap,
            String matKhauMoi) {

        String sql = "UPDATE TAI_KHOAN "
                + "SET MatKhau = ? "
                + "WHERE TenDangNhap = ? "
                + "AND TrangThai = 1";

        try {
            return JdbcUtil.executeUpdate(
                    sql,
                    matKhauMoi,
                    tenDangNhap
            );

        } catch (Exception e) {
            e.printStackTrace();
        }

        return 0;
    }

    // Lay danh sach tai khoan
    @Override
    public List<TaiKhoan> findAll() {

        List<TaiKhoan> list = new ArrayList<>();

        String sql = "SELECT * FROM TAI_KHOAN";

        try (Connection conn = JdbcUtil.getConnection();
             ResultSet rs = JdbcUtil.executeQuery(conn, sql)) {

            while (rs.next()) {

                TaiKhoan tk = new TaiKhoan(
                        rs.getInt("MaTK"),
                        rs.getString("TenDangNhap"),
                        rs.getString("MatKhau"),
                        rs.getString("VaiTro"),
                        rs.getBoolean("TrangThai"),
                        rs.getInt("MaNV")
                );

                list.add(tk);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return list;
    }

    // Tim tai khoan theo ma
    @Override
    public TaiKhoan findById(Integer id) {

        String sql = "SELECT * FROM TAI_KHOAN WHERE MaTK = ?";

        try (Connection conn = JdbcUtil.getConnection();
             ResultSet rs = JdbcUtil.executeQuery(conn, sql, id)) {

            if (rs.next()) {

                return new TaiKhoan(
                        rs.getInt("MaTK"),
                        rs.getString("TenDangNhap"),
                        rs.getString("MatKhau"),
                        rs.getString("VaiTro"),
                        rs.getBoolean("TrangThai"),
                        rs.getInt("MaNV")
                );
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        return null;
    }
}
