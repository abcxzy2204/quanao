package dal;

import model.Product;
import utils.DBUtils;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class ProductDAO {

    public Product getProductById(int productId) {
        Product product = null;
        Connection conn = null; PreparedStatement pst = null; ResultSet rs = null;
        try {
            conn = DBUtils.getConnection();
            String sql = "SELECT id, ten_san_pham, gia, mo_ta, loai_san_pham, so_luong_ton_kho, duong_dan_hinh_anh, duong_dan_chi_tiet FROM san_pham WHERE id = ?";
            pst = conn.prepareStatement(sql); pst.setInt(1, productId); rs = pst.executeQuery();

            if (rs.next()) {
                product = new Product();
                product.setId(rs.getInt("id"));
                product.setTenSanPham(rs.getString("ten_san_pham"));
                product.setGia(rs.getDouble("gia"));
                product.setMoTa(rs.getString("mo_ta"));
                product.setLoaiSanPham(rs.getString("loai_san_pham"));
                product.setSoluongtonkho(rs.getInt("so_luong_ton_kho"));
                product.setImageUrl(rs.getString("duong_dan_hinh_anh"));
                product.setProductUrl(rs.getString("duong_dan_chi_tiet"));
            }
        } catch (SQLException e) { System.err.println("SQL Error in ProductDAO.getProductById: " + e.getMessage()); }
          catch (Exception e) { System.err.println("General Error in ProductDAO.getProductById: " + e.getMessage()); }
          finally { DBUtils.close(conn, pst, rs); }
        return product;
    }

    public boolean updateProductQuantity(int productId, int newQuantity) {
        Connection conn = null; PreparedStatement pst = null; boolean success = false;
        try {
            conn = DBUtils.getConnection();
            String sql = "UPDATE san_pham SET so_luong_ton_kho = ? WHERE id = ?";
            pst = conn.prepareStatement(sql); pst.setInt(1, newQuantity); pst.setInt(2, productId);
            int rowsAffected = pst.executeUpdate(); if (rowsAffected > 0) success = true;
        } catch (SQLException e) { System.err.println("SQL Error in ProductDAO.updateProductQuantity: " + e.getMessage()); }
          catch (Exception e) { System.err.println("General Error in ProductDAO.updateProductQuantity: " + e.getMessage()); }
          finally { DBUtils.close(conn, pst, null); }
        return success;
    }

    /**
     * Lấy tất cả sản phẩm từ cơ sở dữ liệu.
     * Thường dùng cho trang danh sách sản phẩm (nếu không có giới hạn).
     * @return Danh sách các đối tượng Product.
     */
    public List<Product> getAllProducts() {
        List<Product> productList = new ArrayList<>();
        Connection conn = null; PreparedStatement pst = null; ResultSet rs = null;
        try {
            conn = DBUtils.getConnection();
            String sql = "SELECT id, ten_san_pham, gia, mo_ta, loai_san_pham, so_luong_ton_kho, duong_dan_hinh_anh, duong_dan_chi_tiet FROM san_pham ORDER BY id ASC"; // Hoặc DESC tùy thứ tự bạn muốn
            pst = conn.prepareStatement(sql); rs = pst.executeQuery();
            while (rs.next()) {
                Product product = new Product();
                product.setId(rs.getInt("id"));
                product.setTenSanPham(rs.getString("ten_san_pham"));
                product.setGia(rs.getDouble("gia"));
                product.setMoTa(rs.getString("mo_ta"));
                product.setLoaiSanPham(rs.getString("loai_san_pham"));
                product.setSoluongtonkho(rs.getInt("so_luong_ton_kho"));
                product.setImageUrl(rs.getString("duong_dan_hinh_anh"));
                product.setProductUrl(rs.getString("duong_dan_chi_tiet"));
                productList.add(product);
            }
        } catch (SQLException e) { System.err.println("SQL Error in ProductDAO.getAllProducts: " + e.getMessage()); }
          catch (Exception e) { System.err.println("General Error in ProductDAO.getAllProducts: " + e.getMessage()); }
          finally { DBUtils.close(conn, pst, rs); }
        return productList;
    }

    /**
     * Lấy một số lượng sản phẩm giới hạn từ cơ sở dữ liệu.
     * @param limit Số lượng sản phẩm tối đa cần lấy.
     * @return Danh sách các đối tượng Product.
     */
    public List<Product> getProductsLimited(int limit) {
        List<Product> productList = new ArrayList<>();
        Connection conn = null; PreparedStatement pst = null; ResultSet rs = null;
        try {
            conn = DBUtils.getConnection();
            // Lấy sản phẩm theo ID tăng dần và giới hạn số lượng
            String sql = "SELECT id, ten_san_pham, gia, mo_ta, loai_san_pham, so_luong_ton_kho, duong_dan_hinh_anh, duong_dan_chi_tiet FROM san_pham ORDER BY id ASC LIMIT ?";
            pst = conn.prepareStatement(sql);
            pst.setInt(1, limit); // Set tham số limit
            rs = pst.executeQuery();

            while (rs.next()) {
                Product product = new Product();
                product.setId(rs.getInt("id"));
                product.setTenSanPham(rs.getString("ten_san_pham"));
                product.setGia(rs.getDouble("gia"));
                product.setMoTa(rs.getString("mo_ta"));
                product.setLoaiSanPham(rs.getString("loai_san_pham"));
                product.setSoluongtonkho(rs.getInt("so_luong_ton_kho"));
                product.setImageUrl(rs.getString("duong_dan_hinh_anh"));
                product.setProductUrl(rs.getString("duong_dan_chi_tiet"));
                productList.add(product);
            }
        } catch (SQLException e) { System.err.println("SQL Error in ProductDAO.getProductsLimited: " + e.getMessage()); }
          catch (Exception e) { System.err.println("General Error in ProductDAO.getProductsLimited: " + e.getMessage()); }
          finally { DBUtils.close(conn, pst, rs); }
        return productList;
    }


    public boolean addProduct(Product product) {
        Connection conn = null; PreparedStatement pst = null; boolean success = false;
        try {
            conn = DBUtils.getConnection();
            String sql = "INSERT INTO san_pham (ten_san_pham, gia, mo_ta, loai_san_pham, so_luong_ton_kho, duong_dan_hinh_anh, duong_dan_chi_tiet) VALUES (?, ?, ?, ?, ?, ?, ?)";
            pst = conn.prepareStatement(sql);
            pst.setString(1, product.getTenSanPham()); pst.setDouble(2, product.getGia());
            pst.setString(3, product.getMoTa()); pst.setString(4, product.getLoaiSanPham());
            pst.setInt(5, product.getSoluongtonkho());
            pst.setString(6, product.getImageUrl()); pst.setString(7, product.getProductUrl());
            int rowsAffected = pst.executeUpdate(); if (rowsAffected > 0) success = true;
        } catch (SQLException e) { System.err.println("SQL Error in ProductDAO.addProduct: " + e.getMessage()); }
          finally { DBUtils.close(conn, pst, null); }
        return success;
    }

    public boolean updateProduct(Product product) {
        Connection conn = null; PreparedStatement pst = null; boolean success = false;
        try {
            conn = DBUtils.getConnection();
            String sql = "UPDATE san_pham SET ten_san_pham = ?, gia = ?, mo_ta = ?, loai_san_pham = ?, so_luong_ton_kho = ?, duong_dan_hinh_anh = ?, duong_dan_chi_tiet = ? WHERE id = ?";
            pst = conn.prepareStatement(sql);
            pst.setString(1, product.getTenSanPham()); pst.setDouble(2, product.getGia());
            pst.setString(3, product.getMoTa()); pst.setString(4, product.getLoaiSanPham());
            pst.setInt(5, product.getSoluongtonkho());
            pst.setString(6, product.getImageUrl()); pst.setString(7, product.getProductUrl());
            pst.setInt(8, product.getId());
            int rowsAffected = pst.executeUpdate(); if (rowsAffected > 0) success = true;
        } catch (SQLException e) { System.err.println("SQL Error in ProductDAO.updateProduct: " + e.getMessage()); }
          finally { DBUtils.close(conn, pst, null); }
        return success;
    }

    public boolean deleteProduct(int productId) {
        Connection conn = null; PreparedStatement pst = null; boolean success = false;
        try {
            conn = DBUtils.getConnection();
            String sql = "DELETE FROM san_pham WHERE id = ?";
            pst = conn.prepareStatement(sql); pst.setInt(1, productId);
            int rowsAffected = pst.executeUpdate(); if (rowsAffected > 0) success = true;
        } catch (SQLException e) { System.err.println("SQL Error in ProductDAO.deleteProduct: " + e.getMessage()); }
          finally { DBUtils.close(conn, pst, null); }
        return success;
    }
}