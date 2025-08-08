package Servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import model.Product;
import utils.DBUtils;

@WebServlet("/ProductManagementServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2, // 2MB
    maxFileSize = 1024 * 1024 * 10,      // 10MB
    maxRequestSize = 1024 * 1024 * 50    // 50MB
)
public class ProductManagementServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String UPLOAD_DIRECTORY = "thumb";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) action = "list";
        switch (action) {
            case "list": listProducts(request, response); break;
            case "editForm": showEditForm(request, response); break;
            default: listProducts(request, response); break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        if (action == null) action = "list";
        switch (action) {
            case "add": addProduct(request, response); break;
            case "update": updateProduct(request, response); break;
            case "delete": deleteProduct(request, response); break;
            default: listProducts(request, response); break;
        }
    }

    private void listProducts(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        List<Product> productList = new ArrayList<>();
        Connection conn = null; PreparedStatement pst = null; ResultSet rs = null;
        try {
            conn = DBUtils.getConnection();
            String sql = "SELECT id, ten_san_pham, gia, mo_ta, loai_san_pham, duong_dan_hinh_anh, duong_dan_chi_tiet, so_luong_ton_kho FROM san_pham ORDER BY id DESC";
            pst = conn.prepareStatement(sql);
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
                // Bỏ qua size và color
                productList.add(product);
            }
        } catch (SQLException e) {
            e.printStackTrace(); request.setAttribute("message", "Lỗi cơ sở dữ liệu khi tải danh sách sản phẩm: " + e.getMessage()); request.setAttribute("messageType", "error");
        } catch (Exception e) {
            e.printStackTrace(); request.setAttribute("message", "Lỗi hệ thống khi tải danh sách sản phẩm: " + e.getMessage()); request.setAttribute("messageType", "error");
        } finally { DBUtils.close(conn, pst, rs); }
        request.setAttribute("productList", productList);
        request.getRequestDispatcher("/admin/manageProducts.jsp").forward(request, response);
    }

    private void addProduct(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String tenSanPham = request.getParameter("tenSanPham");
        double gia = Double.parseDouble(request.getParameter("gia"));
        int soluongtonkho = Integer.parseInt(request.getParameter("quantity"));
        String loaiSanPham = request.getParameter("loaiSanPham");
        String moTa = request.getParameter("moTa");
        
        String imageUrl = null;
        String productUrl = null;
        try {
            Part filePart = request.getPart("productImage"); String fileName = getFileName(filePart);
            if (fileName != null && !fileName.isEmpty()) {
                String uploadPath = getServletContext().getRealPath("") + java.io.File.separator + UPLOAD_DIRECTORY;
                java.io.File uploadDir = new java.io.File(uploadPath); if (!uploadDir.exists()) uploadDir.mkdir();
                filePart.write(uploadPath + java.io.File.separator + fileName); imageUrl = UPLOAD_DIRECTORY + "/" + fileName;
                productUrl = UPLOAD_DIRECTORY + "/" + fileName;
            }
        } catch (Exception e) {
            e.printStackTrace(); request.setAttribute("message", "Lỗi khi upload ảnh: " + e.getMessage()); request.setAttribute("messageType", "error"); listProducts(request, response); return;
        }
        Connection conn = null; PreparedStatement pst = null;
        try {
            conn = DBUtils.getConnection();
            String sql = "INSERT INTO san_pham (ten_san_pham, gia, so_luong_ton_kho, loai_san_pham, mo_ta, duong_dan_hinh_anh, duong_dan_chi_tiet) VALUES (?, ?, ?, ?, ?, ?, ?)";
            pst = conn.prepareStatement(sql);
            pst.setString(1, tenSanPham); pst.setDouble(2, gia); pst.setInt(3, soluongtonkho);
            pst.setString(4, loaiSanPham); pst.setString(5, moTa); pst.setString(6, imageUrl); pst.setString(7, productUrl);
            int rowsAffected = pst.executeUpdate();
            if (rowsAffected > 0) { request.setAttribute("message", "Thêm sản phẩm thành công!"); request.setAttribute("messageType", "success"); }
            else { request.setAttribute("message", "Thêm sản phẩm thất bại."); request.setAttribute("messageType", "error"); }
        } catch (SQLException e) {
            if (e.getErrorCode() == 1062) { request.setAttribute("message", "Lỗi: Tên sản phẩm đã tồn tại."); }
            else { request.setAttribute("message", "Lỗi cơ sở dữ liệu khi thêm sản phẩm: " + e.getMessage()); }
            request.setAttribute("messageType", "error"); e.printStackTrace();
        } catch (Exception e) {
            request.setAttribute("message", "Lỗi hệ thống khi thêm sản phẩm: " + e.getMessage()); request.setAttribute("messageType", "error"); e.printStackTrace();
        } finally { DBUtils.close(conn, pst, null); }
        listProducts(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("productId"));
        Connection conn = null; PreparedStatement pst = null; ResultSet rs = null; Product productToEdit = null;
        try {
            conn = DBUtils.getConnection();
            String sql = "SELECT id, ten_san_pham, gia, mo_ta, loai_san_pham, duong_dan_hinh_anh, duong_dan_chi_tiet, so_luong_ton_kho FROM san_pham WHERE id = ?";
            pst = conn.prepareStatement(sql); pst.setInt(1, id); rs = pst.executeQuery();
            if (rs.next()) {
                productToEdit = new Product();
                productToEdit.setId(rs.getInt("id"));
                productToEdit.setTenSanPham(rs.getString("ten_san_pham"));
                productToEdit.setGia(rs.getDouble("gia"));
                productToEdit.setMoTa(rs.getString("mo_ta"));
                productToEdit.setLoaiSanPham(rs.getString("loai_san_pham"));
                productToEdit.setSoluongtonkho(rs.getInt("so_luong_ton_kho"));
                productToEdit.setImageUrl(rs.getString("duong_dan_hinh_anh"));
                productToEdit.setProductUrl(rs.getString("duong_dan_chi_tiet"));
            } else { request.setAttribute("message", "Không tìm thấy sản phẩm để chỉnh sửa."); request.setAttribute("messageType", "error"); listProducts(request, response); return; }
        } catch (SQLException e) {
            e.printStackTrace(); request.setAttribute("message", "Lỗi cơ sở dữ liệu khi tải thông tin sản phẩm: " + e.getMessage()); request.setAttribute("messageType", "error"); listProducts(request, response); return;
        } catch (Exception e) {
            e.printStackTrace(); request.setAttribute("message", "Lỗi hệ thống khi tải thông tin sản phẩm: " + e.getMessage()); request.setAttribute("messageType", "error"); listProducts(request, response); return;
        } finally { DBUtils.close(conn, pst, rs); }
        request.setAttribute("productToEdit", productToEdit);
        request.getRequestDispatcher("/admin/editProduct.jsp").forward(request, response);
    }

    private void updateProduct(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("productId"));
        String tenSanPham = request.getParameter("tenSanPham");
        double gia = Double.parseDouble(request.getParameter("gia"));
        int soluongtonkho = Integer.parseInt(request.getParameter("quantity"));
        String loaiSanPham = request.getParameter("loaiSanPham");
        String moTa = request.getParameter("moTa");
        
        String existingImageUrl = request.getParameter("existingImageUrl");
        String newImageUrl = existingImageUrl;
        String productUrl = null;
        try {
            Part filePart = request.getPart("productImage"); String fileName = getFileName(filePart);
            if (fileName != null && !fileName.isEmpty()) {
                String uploadPath = getServletContext().getRealPath("") + java.io.File.separator + UPLOAD_DIRECTORY;
                java.io.File uploadDir = new java.io.File(uploadPath); if (!uploadDir.exists()) uploadDir.mkdir();
                filePart.write(uploadPath + java.io.File.separator + fileName); newImageUrl = UPLOAD_DIRECTORY + "/" + fileName;
                if (existingImageUrl != null && !existingImageUrl.isEmpty()) {
                    String oldFullPath = getServletContext().getRealPath("") + java.io.File.separator + existingImageUrl.replace("/", java.io.File.separator);
                    java.io.File oldFile = new java.io.File(oldFullPath); if (oldFile.exists() && !oldFile.isDirectory()) { oldFile.delete(); System.out.println("DEBUG: Đã xóa ảnh cũ: " + oldFullPath); }
                }
                productUrl = UPLOAD_DIRECTORY + "/" + fileName;
            }
        } catch (Exception e) {
            e.printStackTrace(); request.setAttribute("message", "Lỗi khi upload ảnh mới: " + e.getMessage()); request.setAttribute("messageType", "error"); listProducts(request, response); return;
        }
        Connection conn = null; PreparedStatement pst = null;
        try {
            conn = DBUtils.getConnection();
            String sql = "UPDATE san_pham SET ten_san_pham = ?, gia = ?, so_luong_ton_kho = ?, loai_san_pham = ?, mo_ta = ?, duong_dan_hinh_anh = ?, duong_dan_chi_tiet = ? WHERE id = ?";
            pst = conn.prepareStatement(sql);
            pst.setString(1, tenSanPham); pst.setDouble(2, gia); pst.setInt(3, soluongtonkho);
            pst.setString(4, loaiSanPham); pst.setString(5, moTa); pst.setString(6, newImageUrl); pst.setString(7, productUrl);
            pst.setInt(8, id);
            int rowsAffected = pst.executeUpdate();
            if (rowsAffected > 0) { request.setAttribute("message", "Cập nhật sản phẩm thành công!"); request.setAttribute("messageType", "success"); }
            else { request.setAttribute("message", "Cập nhật sản phẩm thất bại hoặc không có thay đổi."); request.setAttribute("messageType", "error"); }
        } catch (SQLException e) {
            if (e.getErrorCode() == 1062) { request.setAttribute("message", "Lỗi: Tên sản phẩm đã tồn tại."); }
            else { request.setAttribute("message", "Lỗi cơ sở dữ liệu khi cập nhật sản phẩm: " + e.getMessage()); }
            request.setAttribute("messageType", "error"); e.printStackTrace();
        } catch (Exception e) {
            request.setAttribute("message", "Lỗi hệ thống khi cập nhật sản phẩm: " + e.getMessage()); request.setAttribute("messageType", "error"); e.printStackTrace();
        } finally { DBUtils.close(conn, pst, null); }
        listProducts(request, response);
    }

    private void deleteProduct(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("productId"));
        Connection conn = null; PreparedStatement pst = null;
        try {
            conn = DBUtils.getConnection();
            String imageUrlToDelete = null;
            try (PreparedStatement selectPst = conn.prepareStatement("SELECT duong_dan_hinh_anh FROM san_pham WHERE id = ?")) {
                selectPst.setInt(1, id);
                try (ResultSet rs = selectPst.executeQuery()) { if (rs.next()) imageUrlToDelete = rs.getString("duong_dan_hinh_anh"); }
            }
            String sql = "DELETE FROM san_pham WHERE id = ?";
            pst = conn.prepareStatement(sql); pst.setInt(1, id);
            int rowsAffected = pst.executeUpdate();
            if (rowsAffected > 0) {
                if (imageUrlToDelete != null && !imageUrlToDelete.isEmpty()) {
                    String fullPath = getServletContext().getRealPath("") + java.io.File.separator + imageUrlToDelete.replace("/", java.io.File.separator);
                    java.io.File fileToDelete = new java.io.File(fullPath); if (fileToDelete.exists() && !fileToDelete.isDirectory()) { fileToDelete.delete(); System.out.println("DEBUG: Đã xóa file ảnh: " + fullPath); }
                }
                request.setAttribute("message", "Xóa sản phẩm thành công!"); request.setAttribute("messageType", "success");
            } else { request.setAttribute("message", "Xóa sản phẩm thất bại hoặc không tìm thấy."); request.setAttribute("messageType", "error"); }
        } catch (SQLException e) {
            e.printStackTrace(); request.setAttribute("message", "Lỗi cơ sở dữ liệu khi xóa sản phẩm: " + e.getMessage()); request.setAttribute("messageType", "error");
        } catch (Exception e) {
            e.printStackTrace(); request.setAttribute("message", "Lỗi hệ thống khi xóa sản phẩm: " + e.getMessage()); request.setAttribute("messageType", "error");
        } finally { DBUtils.close(conn, pst, null); }
        listProducts(request, response);
    }

    private String getFileName(final Part part) {
        for (String content : part.getHeader("content-disposition").split(";")) {
            if (content.trim().startsWith("filename")) {
                return content.substring(content.indexOf('=') + 1).trim().replace("\"", "");
            }
        }
        return null;
    }
}