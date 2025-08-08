package Servlet;

import dal.ProductDAO;
import model.Product;
import utils.DBUtils;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/search")
public class SearchServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String searchQuery = request.getParameter("q");
        
        if (searchQuery == null || searchQuery.trim().isEmpty()) {
            // Nếu không có từ khóa tìm kiếm, chuyển về trang chủ
            response.sendRedirect(request.getContextPath() + "/home");
            return;
        }
        
        List<Product> searchResults = searchProducts(searchQuery.trim());
        request.setAttribute("searchResults", searchResults);
        request.setAttribute("searchQuery", searchQuery);
        request.setAttribute("totalResults", searchResults.size());
        
        // Forward đến trang kết quả tìm kiếm
        request.getRequestDispatcher("/search-results.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doGet(request, response);
    }
    
    private List<Product> searchProducts(String searchQuery) {
        List<Product> results = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pst = null;
        ResultSet rs = null;
        
        try {
            conn = DBUtils.getConnection();
            // Tìm kiếm theo tên sản phẩm, mô tả và loại sản phẩm
            String sql = "SELECT id, ten_san_pham, gia, mo_ta, loai_san_pham, " +
                        "so_luong_ton_kho, duong_dan_hinh_anh, duong_dan_chi_tiet " +
                        "FROM san_pham " +
                        "WHERE LOWER(ten_san_pham) LIKE LOWER(?) " +
                        "OR LOWER(mo_ta) LIKE LOWER(?) " +
                        "OR LOWER(loai_san_pham) LIKE LOWER(?) " +
                        "ORDER BY ten_san_pham ASC";
            
            pst = conn.prepareStatement(sql);
            String searchPattern = "%" + searchQuery + "%";
            pst.setString(1, searchPattern);
            pst.setString(2, searchPattern);
            pst.setString(3, searchPattern);
            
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
                results.add(product);
            }
            
        } catch (SQLException e) {
            System.err.println("SQL Error in SearchServlet.searchProducts: " + e.getMessage());
        } catch (Exception e) {
            System.err.println("General Error in SearchServlet.searchProducts: " + e.getMessage());
        } finally {
            DBUtils.close(conn, pst, rs);
        }
        
        return results;
    }
} 