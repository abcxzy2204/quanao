package model;

import java.io.Serializable;

public class Product implements Serializable {
    private int id;
    private String tenSanPham;
    private double gia;
    private String moTa;
    private String loaiSanPham;
    private int soluongtonkho;
    private String imageUrl;
    private String productUrl;
    
    public Product() {
    }

    // Constructor đầy đủ
    public Product(int id, String tenSanPham, double gia, String moTa, String loaiSanPham, int soluongtonkho, String imageUrl, String productUrl) {
        this.id = id;
        this.tenSanPham = tenSanPham;
        this.gia = gia;
        this.moTa = moTa;
        this.loaiSanPham = loaiSanPham;
        this.soluongtonkho = soluongtonkho;
        this.imageUrl = imageUrl;
        this.productUrl = productUrl;
    }

    // --- Getters và Setters ---
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getTenSanPham() { return tenSanPham; }
    public void setTenSanPham(String tenSanPham) { this.tenSanPham = tenSanPham; }

    public double getGia() { return gia; }
    public void setGia(double gia) { this.gia = gia; }

    public String getMoTa() { return moTa; }
    public void setMoTa(String moTa) { this.moTa = moTa; }

    public String getLoaiSanPham() { return loaiSanPham; }
    public void setLoaiSanPham(String loaiSanPham) { this.loaiSanPham = loaiSanPham; }

    public int getSoluongtonkho() { return soluongtonkho; }
    public void setSoluongtonkho(int soluongtonkho) { this.soluongtonkho = soluongtonkho; }

    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }

    public String getProductUrl() { return productUrl; }
    public void setProductUrl(String productUrl) { this.productUrl = productUrl; }

    @Override
    public String toString() {
        return "Product{" +
                "id=" + id +
                ", tenSanPham='" + tenSanPham + '\'' +
                ", gia=" + gia +
                ", moTa='" + moTa + '\'' +
                ", loaiSanPham='" + loaiSanPham + '\'' +
                ", soluongtonkho=" + soluongtonkho +
                ", imageUrl='" + imageUrl + '\'' +
                ", productUrl='" + productUrl + '\'' +
                '}';
    }
}