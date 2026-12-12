package dao;

import entity.CartItem;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.Statement;
import java.util.Collection;
import util.JdbcUtil;

public class BanHangDAO {

    public int getDefaultMaNV() {
        String sql = "SELECT TOP 1 MaNV FROM NHAN_VIEN ORDER BY MaNV ASC";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 1;
    }

    private boolean hasPhuongThucTTColumn(Connection conn) {
        String sql = "SELECT TOP 1 * FROM HOA_DON";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            ResultSetMetaData meta = rs.getMetaData();
            for (int i = 1; i <= meta.getColumnCount(); i++) {
                if ("PhuongThucTT".equalsIgnoreCase(meta.getColumnName(i))) {
                    return true;
                }
            }
        } catch (Exception ignored) {}
        return false;
    }

    public int thanhToan(int maNV, double tongTien, double tienKhachDua, double tienThua,
                         String phuongThucTT, Collection<CartItem> items) {
        String sqlCT = "INSERT INTO CHI_TIET_HOA_DON (MaHD, MaSPKC, SoLuong, DonGia, ThanhTien) VALUES (?, ?, ?, ?, ?)";
        String sqlTruTon = "UPDATE SAN_PHAM_KICH_CO SET SoLuongTon = SoLuongTon - ? WHERE MaSPKC = ? AND SoLuongTon >= ?";

        try (Connection conn = JdbcUtil.getConnection()) {
            conn.setAutoCommit(false);
            try {
                boolean hasPtColumn = hasPhuongThucTTColumn(conn);
                String sqlHD = hasPtColumn
                        ? "INSERT INTO HOA_DON (MaNV, NgayLap, TongTien, TienKhachDua, TienThua, PhuongThucTT, TrangThai) VALUES (?, GETDATE(), ?, ?, ?, ?, 1)"
                        : "INSERT INTO HOA_DON (MaNV, NgayLap, TongTien, TienKhachDua, TienThua, TrangThai) VALUES (?, GETDATE(), ?, ?, ?, 1)";

                int newMaHD = 0;
                try (PreparedStatement psHD = conn.prepareStatement(sqlHD, Statement.RETURN_GENERATED_KEYS)) {
                    psHD.setInt(1, maNV);
                    psHD.setDouble(2, tongTien);
                    psHD.setDouble(3, tienKhachDua);
                    psHD.setDouble(4, tienThua);
                    if (hasPtColumn) {
                        psHD.setString(5, phuongThucTT);
                    }
                    psHD.executeUpdate();
                    try (ResultSet rs = psHD.getGeneratedKeys()) {
                        if (rs.next()) {
                            newMaHD = rs.getInt(1);
                        }
                    }
                }

                if (newMaHD <= 0) {
                    conn.rollback();
                    return 0;
                }

                try (PreparedStatement psCT = conn.prepareStatement(sqlCT);
                     PreparedStatement psTon = conn.prepareStatement(sqlTruTon)) {
                    for (CartItem item : items) {
                        psTon.setInt(1, item.getSoLuong());
                        psTon.setInt(2, item.getMaSPKC());
                        psTon.setInt(3, item.getSoLuong());
                        if (psTon.executeUpdate() == 0) {
                            conn.rollback();
                            return -1;
                        }

                        psCT.setInt(1, newMaHD);
                        psCT.setInt(2, item.getMaSPKC());
                        psCT.setInt(3, item.getSoLuong());
                        psCT.setDouble(4, item.getDonGia());
                        psCT.setDouble(5, item.getThanhTien());
                        psCT.addBatch();
                    }
                    psCT.executeBatch();
                }

                conn.commit();
                return newMaHD;
            } catch (Exception ex) {
                conn.rollback();
                ex.printStackTrace();
                return 0;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (Exception e) {
            e.printStackTrace();
            return 0;
        }
    }
}