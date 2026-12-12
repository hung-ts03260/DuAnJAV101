package dao;

import entity.ChiTietHoaDonInfo;
import entity.HoaDonInfo;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.util.ArrayList;
import java.util.List;
import util.JdbcUtil;

public class HoaDonDAO {

    private boolean hasColumn(ResultSet rs, String colName) {
        try {
            ResultSetMetaData meta = rs.getMetaData();
            for (int i = 1; i <= meta.getColumnCount(); i++) {
                if (meta.getColumnName(i).equalsIgnoreCase(colName)) {
                    return true;
                }
            }
        } catch (Exception ignored) {
        }
        return false;
    }

    private String resolveTenNV(ResultSet rs) {
        try {
            String[] candidates = {"HoTen", "TenNV", "HoVaTen", "FullName"};
            for (String col : candidates) {
                if (hasColumn(rs, col)) {
                    String val = rs.getString(col);
                    if (val != null && !val.trim().isEmpty()) {
                        return val;
                    }
                }
            }
            int maNV = rs.getInt("MaNV");
            return maNV > 0 ? ("Nhân viên #" + maNV) : "N/A";
        } catch (Exception e) {
            return "N/A";
        }
    }

    private String resolveTenKichCo(ResultSet rs) {
        try {
            String[] candidates = {"TenKichCo", "SoSize", "KichCo", "Size"};
            for (String col : candidates) {
                if (hasColumn(rs, col)) {
                    String val = rs.getString(col);
                    if (val != null && !val.trim().isEmpty()) {
                        return val;
                    }
                }
            }
        } catch (Exception ignored) {
        }
        return "";
    }

    private HoaDonInfo mapHoaDonRow(ResultSet rs) throws Exception {
        HoaDonInfo hd = new HoaDonInfo();
        hd.setMaHD(rs.getInt("MaHD"));
        hd.setMaNV(rs.getInt("MaNV"));
        hd.setTenNV(resolveTenNV(rs));
        hd.setNgayLap(rs.getTimestamp("NgayLap"));
        hd.setTongTien(rs.getDouble("TongTien"));
        hd.setTienKhachDua(hasColumn(rs, "TienKhachDua") ? rs.getDouble("TienKhachDua") : rs.getDouble("TongTien"));
        hd.setTienThua(hasColumn(rs, "TienThua") ? rs.getDouble("TienThua") : 0.0);
        hd.setPhuongThucTT(hasColumn(rs, "PhuongThucTT") && rs.getString("PhuongThucTT") != null
                ? rs.getString("PhuongThucTT") : "Tiền mặt");
        hd.setTrangThai(rs.getBoolean("TrangThai"));
        return hd;
    }

    public List<HoaDonInfo> searchHoaDon(Integer filterMaNV, String keyword, String tuNgay, String denNgay, String trangThai) {
        List<HoaDonInfo> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
                "SELECT hd.*, nv.* FROM HOA_DON hd LEFT JOIN NHAN_VIEN nv ON hd.MaNV = nv.MaNV WHERE 1=1 ");
        List<Object> params = new ArrayList<>();

        if (filterMaNV != null) {
            sql.append("AND hd.MaNV = ? ");
            params.add(filterMaNV);
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            String kw = keyword.trim().replace("#", "");
            sql.append("AND (CAST(hd.MaHD AS VARCHAR(20)) LIKE ? OR CAST(hd.MaNV AS VARCHAR(20)) LIKE ?) ");
            params.add("%" + kw + "%");
            params.add("%" + kw + "%");
        }
        if (tuNgay != null && !tuNgay.trim().isEmpty()) {
            sql.append("AND CAST(hd.NgayLap AS DATE) >= ? ");
            params.add(Date.valueOf(tuNgay.trim()));
        }
        if (denNgay != null && !denNgay.trim().isEmpty()) {
            sql.append("AND CAST(hd.NgayLap AS DATE) <= ? ");
            params.add(Date.valueOf(denNgay.trim()));
        }
        if ("1".equals(trangThai) || "0".equals(trangThai)) {
            sql.append("AND hd.TrangThai = ? ");
            params.add(Integer.parseInt(trangThai));
        }

        sql.append("ORDER BY hd.NgayLap DESC, hd.MaHD DESC");

        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapHoaDonRow(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public HoaDonInfo findHoaDonById(int maHD) {
        String sql = "SELECT hd.*, nv.* FROM HOA_DON hd LEFT JOIN NHAN_VIEN nv ON hd.MaNV = nv.MaNV WHERE hd.MaHD = ?";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maHD);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapHoaDonRow(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<ChiTietHoaDonInfo> getChiTietByMaHD(int maHD) {
        List<ChiTietHoaDonInfo> list = new ArrayList<>();
        String sql = "SELECT ct.MaHD, ct.MaSPKC, ct.SoLuong, ct.DonGia, ct.ThanhTien, "
                   + "sp.MaSP, sp.TenSP, sp.HinhAnh, kc.* "
                   + "FROM CHI_TIET_HOA_DON ct "
                   + "JOIN SAN_PHAM_KICH_CO spkc ON ct.MaSPKC = spkc.MaSPKC "
                   + "JOIN SAN_PHAM sp ON spkc.MaSP = sp.MaSP "
                   + "JOIN KICH_CO kc ON spkc.MaKichCo = kc.MaKichCo "
                   + "WHERE ct.MaHD = ?";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maHD);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ChiTietHoaDonInfo item = new ChiTietHoaDonInfo();
                    item.setMaSPKC(rs.getInt("MaSPKC"));
                    item.setMaSP(rs.getString("MaSP"));
                    item.setTenSP(rs.getString("TenSP"));
                    item.setHinhAnh(rs.getString("HinhAnh"));
                    item.setTenKichCo(resolveTenKichCo(rs));
                    item.setSoLuong(rs.getInt("SoLuong"));
                    item.setDonGia(rs.getDouble("DonGia"));
                    item.setThanhTien(rs.getDouble("ThanhTien"));
                    list.add(item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean huyHoaDon(int maHD) {
        String sqlHuy = "UPDATE HOA_DON SET TrangThai = 0 WHERE MaHD = ? AND TrangThai = 1";
        String sqlGetCT = "SELECT MaSPKC, SoLuong FROM CHI_TIET_HOA_DON WHERE MaHD = ?";
        String sqlHoanTon = "UPDATE SAN_PHAM_KICH_CO SET SoLuongTon = SoLuongTon + ?, NgayCapNhat = GETDATE(), TrangThai = 1 WHERE MaSPKC = ?";

        try (Connection conn = JdbcUtil.getConnection()) {
            conn.setAutoCommit(false);
            try {
                int updated;
                try (PreparedStatement psHuy = conn.prepareStatement(sqlHuy)) {
                    psHuy.setInt(1, maHD);
                    updated = psHuy.executeUpdate();
                }
                if (updated == 0) {
                    conn.rollback();
                    return false;
                }

                try (PreparedStatement psCT = conn.prepareStatement(sqlGetCT);
                     PreparedStatement psTon = conn.prepareStatement(sqlHoanTon)) {
                    psCT.setInt(1, maHD);
                    try (ResultSet rs = psCT.executeQuery()) {
                        while (rs.next()) {
                            psTon.setInt(1, rs.getInt("SoLuong"));
                            psTon.setInt(2, rs.getInt("MaSPKC"));
                            psTon.addBatch();
                        }
                    }
                    psTon.executeBatch();
                }

                conn.commit();
                return true;
            } catch (Exception ex) {
                conn.rollback();
                ex.printStackTrace();
                return false;
            } finally {
                conn.setAutoCommit(true);
            }
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}