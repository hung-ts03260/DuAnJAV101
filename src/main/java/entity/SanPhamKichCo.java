package entity;

import java.sql.Timestamp;

public class SanPhamKichCo {
    private int maSPKC;
    private String maSP;
    private int maKichCo;
    private int soLuongTon;
    private Timestamp ngayCapNhat;
    private boolean trangThai;

    private String tenKichCo;
    private String tenSP;
    private double giaBan;

    public int getMaSPKC() { return maSPKC; }
    public void setMaSPKC(int maSPKC) { this.maSPKC = maSPKC; }

    public String getMaSP() { return maSP; }
    public void setMaSP(String maSP) { this.maSP = maSP; }

    public int getMaKichCo() { return maKichCo; }
    public void setMaKichCo(int maKichCo) { this.maKichCo = maKichCo; }

    public int getMaKC() { return maKichCo; }
    public void setMaKC(int maKC) { this.maKichCo = maKC; }

    public int getSoLuongTon() { return soLuongTon; }
    public void setSoLuongTon(int soLuongTon) { this.soLuongTon = soLuongTon; }

    public Timestamp getNgayCapNhat() { return ngayCapNhat; }
    public void setNgayCapNhat(Timestamp ngayCapNhat) { this.ngayCapNhat = ngayCapNhat; }

    public boolean isTrangThai() { return trangThai; }
    public void setTrangThai(boolean trangThai) { this.trangThai = trangThai; }

    public String getTenKichCo() { return tenKichCo; }
    public void setTenKichCo(String tenKichCo) { this.tenKichCo = tenKichCo; }

    public String getTenSP() { return tenSP; }
    public void setTenSP(String tenSP) { this.tenSP = tenSP; }

    public double getGiaBan() { return giaBan; }
    public void setGiaBan(double giaBan) { this.giaBan = giaBan; }
}