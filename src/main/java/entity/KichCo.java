package entity;

public class KichCo {
    private int maKichCo;
    private String tenKichCo;

    public KichCo() {}

    public KichCo(int maKichCo, String tenKichCo) {
        this.maKichCo = maKichCo;
        this.tenKichCo = tenKichCo;
    }

    public int getMaKichCo() { return maKichCo; }
    public void setMaKichCo(int maKichCo) { this.maKichCo = maKichCo; }

    public int getMaKC() { return maKichCo; }
    public void setMaKC(int maKC) { this.maKichCo = maKC; }

    public String getTenKichCo() { return tenKichCo; }
    public void setTenKichCo(String tenKichCo) { this.tenKichCo = tenKichCo; }
}