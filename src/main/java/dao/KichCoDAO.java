package dao;

import entity.KichCo;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import util.JdbcUtil;

public class KichCoDAO {

    public List<KichCo> findAll() {
        List<KichCo> list = new ArrayList<>();
        String sql = "SELECT * FROM KICH_CO ORDER BY 1 ASC";
        try (Connection conn = JdbcUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                KichCo kc = new KichCo();
                kc.setMaKichCo(rs.getInt(1));
                kc.setTenKichCo(rs.getString(2));
                list.add(kc);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}