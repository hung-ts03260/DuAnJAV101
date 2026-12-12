package entity;

public class CartItem {
    private int maSPKC;
    private String maSP;
    private String tenSP;
    private String tenKichCo;
    private double donGia;
    private int soLuong;
    private int soLuongTon;

    public CartItem() {}

    public CartItem(int maSPKC, String maSP, String tenSP, String tenKichCo, double donGia, int soLuong, int soLuongTon) {
        this.maSPKC = maSPKC;
        this.maSP = maSP;
        this.tenSP = tenSP;
        this.tenKichCo = tenKichCo;
        this.donGia = donGia;
        this.soLuong = soLuong;
        this.soLuongTon = soLuongTon;
    }

    public double getThanhTien() {
        return donGia * soLuong;
    }

    public int getMaSPKC() { return maSPKC; }
    public void setMaSPKC(int maSPKC) { this.maSPKC = maSPKC; }

    public String getMaSP() { return maSP; }
    public void setMaSP(String maSP) { this.maSP = maSP; }

    public String getTenSP() { return tenSP; }
    public void setTenSP(String tenSP) { this.tenSP = tenSP; }

    public String getTenKichCo() { return tenKichCo; }
    public void setTenKichCo(String tenKichCo) { this.tenKichCo = tenKichCo; }

    public double getDonGia() { return donGia; }
    public void setDonGia(double donGia) { this.donGia = donGia; }

    public int getSoLuong() { return soLuong; }
    public void setSoLuong(int soLuong) { this.soLuong = soLuong; }

    public int getSoLuongTon() { return soLuongTon; }
    public void setSoLuongTon(int soLuongTon) { this.soLuongTon = soLuongTon; }
}