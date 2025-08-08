package Servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.util.logging.Level;
import java.util.logging.Logger;

import utils.DBUtils;
import model.Product;
import dal.OrderDAO;
import dal.ProductDAO;
import dal.DBContext;

@WebServlet("/ReportServlet")
public class ReportServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private OrderDAO orderDAO;
    private ProductDAO productDAO;

    @Override
    public void init() throws ServletException {
        orderDAO = new OrderDAO();
        productDAO = new ProductDAO();
    }

    /**
     * Kiểm tra quyền admin
     */
    private boolean isAdmin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("isAdmin") == null || !(Boolean) session.getAttribute("isAdmin")) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=Bạn không có quyền truy cập trang báo cáo.");
            return false;
        }
        return true;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        if (!isAdmin(request, response)) {
            return;
        }

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        try {
            // Lấy doanh thu theo tháng
            List<Map<String, Object>> monthlyRevenue = getMonthlyRevenue();
            
            request.setAttribute("monthlyRevenue", monthlyRevenue);
            
            request.getRequestDispatcher("/admin/reports.jsp").forward(request, response);
            
        } catch (Exception ex) {
            Logger.getLogger(ReportServlet.class.getName()).log(Level.SEVERE, null, ex);
            request.setAttribute("error", "Lỗi khi tải báo cáo: " + ex.getMessage());
            request.getRequestDispatcher("/admin/reports.jsp").forward(request, response);
        }
    }

    /**
     * Lấy tổng doanh thu từ đơn hàng đã giao (giống như OrderManagementServlet)
     */
    private double getTotalRevenue() throws SQLException, Exception {
        String query = "SELECT SUM(totalAmount) as totalRevenue FROM Orders WHERE status = 'Delivered'";
        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getDouble("totalRevenue");
            }
        }
        return 0.0;
    }

    /**
     * Lấy doanh thu theo tháng
     */
    private List<Map<String, Object>> getMonthlyRevenue() throws SQLException, Exception {
        String query = "SELECT YEAR(orderDate) as year, MONTH(orderDate) as month, " +
                      "SUM(totalAmount) as revenue " +
                      "FROM Orders " +
                      "WHERE status = 'Delivered' " +
                      "GROUP BY YEAR(orderDate), MONTH(orderDate) " +
                      "ORDER BY year DESC, month DESC";
        
        List<Map<String, Object>> monthlyData = new ArrayList<>();
        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> monthData = new LinkedHashMap<>();
                monthData.put("year", rs.getInt("year"));
                monthData.put("month", rs.getInt("month"));
                monthData.put("revenue", rs.getDouble("revenue"));
                monthlyData.add(monthData);
            }
        }
        return monthlyData;
    }

    /**
     * Lấy thống kê sản phẩm
     */
    private List<Map<String, Object>> getProductStatistics() throws SQLException, Exception {
        String query = "SELECT sp.ten_san_pham as productName, sp.gia as price, sp.so_luong_ton_kho as stock " +
                      "FROM san_pham sp " +
                      "ORDER BY sp.so_luong_ton_kho ASC";
        
        List<Map<String, Object>> productData = new ArrayList<>();
        try (Connection con = DBContext.getConnection();
             PreparedStatement ps = con.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> product = new LinkedHashMap<>();
                product.put("name", rs.getString("productName"));
                product.put("price", rs.getDouble("price"));
                product.put("stock", rs.getInt("stock"));
                productData.add(product);
            }
        }
        return productData;
    }
}