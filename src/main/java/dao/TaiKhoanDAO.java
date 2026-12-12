package dao;

import entity.TaiKhoan;
import java.lang.reflect.Method;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import util.JdbcUtil;

public class TaiKhoanDAO {

    public TaiKhoan findByTenDangNhap(String tenDangNhap) {
        if (tenDangNhap == null || tenDangNhap.isBlank()) {
            return null;
        }
        String sql = "SELECT * FROM TAI_KHOAN WHERE TenDangNhap = ?";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tenDangNhap.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    TaiKhoan tk = new TaiKhoan();
                    tk.setTenDangNhap(rs.getString("TenDangNhap"));
                    tk.setMatKhau(rs.getString("MatKhau"));
                    tk.setTrangThai(rs.getBoolean("TrangThai"));

                    ResultSetMetaData meta = rs.getMetaData();
                    Method[] methods = TaiKhoan.class.getMethods();
                    for (int i = 1; i <= meta.getColumnCount(); i++) {
                        String col = meta.getColumnName(i).toLowerCase();
                        if (col.equals("tendangnhap") || col.equals("matkhau") || col.equals("trangthai")) {
                            continue;
                        }
                        String targetSetter = "set" + col;
                        for (int j = 0; j < methods.length; j++) {
                            Method m = methods[j];
                            if (m.getName().toLowerCase().equals(targetSetter) && m.getParameterCount() == 1) {
                                Class paramType = m.getParameterTypes()[0];
                                if (paramType == int.class || paramType == Integer.class) {
                                    m.invoke(tk, rs.getInt(i));
                                } else if (paramType == String.class) {
                                    m.invoke(tk, rs.getString(i));
                                } else if (paramType == boolean.class || paramType == Boolean.class) {
                                    m.invoke(tk, rs.getBoolean(i));
                                }
                                break;
                            }
                        }
                    }
                    return tk;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean verifyRecoveryInfo(String tenDangNhap, String soDienThoai) {
        String sql = "SELECT 1 FROM TAI_KHOAN tk "
                   + "JOIN NHAN_VIEN nv ON tk.MaNV = nv.MaNV "
                   + "WHERE tk.TenDangNhap = ? AND nv.SoDienThoai = ? AND tk.TrangThai = 1";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tenDangNhap);
            ps.setString(2, soDienThoai);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            String fallbackSql = "SELECT 1 FROM TAI_KHOAN tk "
                               + "JOIN NHAN_VIEN nv ON tk.MaNV = nv.MaNV "
                               + "WHERE tk.TenDangNhap = ? AND nv.SDT = ? AND tk.TrangThai = 1";
            try (Connection conn = JdbcUtil.getConnection();
                 PreparedStatement ps = conn.prepareStatement(fallbackSql)) {
                ps.setString(1, tenDangNhap);
                ps.setString(2, soDienThoai);
                try (ResultSet rs = ps.executeQuery()) {
                    return rs.next();
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public int updatePassword(String tenDangNhap, String matKhauMoi) {
        String sql = "UPDATE TAI_KHOAN SET MatKhau = ? WHERE TenDangNhap = ?";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, matKhauMoi);
            ps.setString(2, tenDangNhap);
            return ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
}