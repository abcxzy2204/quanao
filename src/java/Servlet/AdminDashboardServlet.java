package Servlet;

import dal.OrderDAO;
import dal.ProductDAO;
import dal.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Order;
import model.Product;
import model.User;

import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/AdminDashboardServlet")
public class AdminDashboardServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("isAdmin") == null || 
            !(Boolean)session.getAttribute("isAdmin")) {
            response.sendRedirect(request.getContextPath() + "/taikhoan.jsp?error=Bạn không có quyền truy cập trang quản trị.");
            return;
        }
        
        try {
            // Lấy dữ liệu thống kê
            Map<String, Object> dashboardData = getDashboardData();
            request.setAttribute("dashboardData", dashboardData);
            
            // Chuyển hướng đến admin dashboard
            request.getRequestDispatcher("/admin/adminDashboard.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Lỗi khi tải dữ liệu dashboard");
        }
    }
    
    private Map<String, Object> getDashboardData() throws SQLException, Exception {
        Map<String, Object> data = new HashMap<>();
        
        // Khởi tạo các DAO
        UserDAO userDAO = new UserDAO();
        ProductDAO productDAO = new ProductDAO();
        OrderDAO orderDAO = new OrderDAO();
        
        // Lấy thống kê tổng quan
        List<User> allUsers = userDAO.getAllUsers();
        List<Product> allProducts = productDAO.getAllProducts();
        List<Order> allOrders = orderDAO.getAllOrders();
        
        // Tính toán thống kê
        int totalUsers = allUsers.size();
        int totalProducts = allProducts.size();
        int totalOrders = allOrders.size();
        
        // Tính doanh thu tháng này - chỉ tính đơn hàng đã giao trong tháng hiện tại
        double monthlyRevenue = calculateMonthlyRevenue(allOrders);
        
        // Tính tổng doanh thu - tất cả đơn hàng đã giao
        double totalRevenue = calculateTotalRevenue(allOrders);
        
        // Lấy đơn hàng mới (7 ngày gần đây)
        List<Order> recentOrders = getRecentOrders(allOrders, 7);
        
        // Lấy người dùng mới đăng ký (7 ngày gần đây)
        List<User> recentUsers = getRecentUsers(allUsers, 7);
        
        // Lấy sản phẩm mới cập nhật (7 ngày gần đây)
        List<Product> recentProducts = getRecentProducts(allProducts, 7);
        
        // Đóng gói dữ liệu
        data.put("totalUsers", totalUsers);
        data.put("totalProducts", totalProducts);
        data.put("totalOrders", totalOrders);
        data.put("monthlyRevenue", monthlyRevenue);
        data.put("totalRevenue", totalRevenue);
        data.put("recentOrders", recentOrders);
        data.put("recentUsers", recentUsers);
        data.put("recentProducts", recentProducts);
        
        return data;
    }
    
    private double calculateMonthlyRevenue(List<Order> allOrders) {
        // Lấy tháng và năm hiện tại
        Calendar now = Calendar.getInstance();
        int currentMonth = now.get(Calendar.MONTH);
        int currentYear = now.get(Calendar.YEAR);
        
        double monthlyRevenue = 0.0;
        
        for (Order order : allOrders) {
            if (order.getStatus() != null && 
                order.getStatus().equals("Delivered") && 
                order.getOrderDate() != null) {
                
                Calendar orderDate = Calendar.getInstance();
                orderDate.setTime(order.getOrderDate());
                
                // Kiểm tra xem đơn hàng có phải trong tháng hiện tại không
                if (orderDate.get(Calendar.MONTH) == currentMonth && 
                    orderDate.get(Calendar.YEAR) == currentYear) {
                    monthlyRevenue += order.getTotalAmount();
                }
            }
        }
        
        return monthlyRevenue;
    }
    
    private double calculateTotalRevenue(List<Order> allOrders) {
        double totalRevenue = 0.0;
        
        for (Order order : allOrders) {
            if (order.getStatus() != null && 
                order.getStatus().equals("Delivered")) {
                totalRevenue += order.getTotalAmount();
            }
        }
        
        return totalRevenue;
    }
    
    private List<Order> getRecentOrders(List<Order> allOrders, int days) {
        long cutoffTime = System.currentTimeMillis() - (days * 24 * 60 * 60 * 1000L);
        List<Order> recentOrders = new ArrayList<>();
        
        for (Order order : allOrders) {
            if (order.getOrderDate() != null && 
                order.getOrderDate().getTime() >= cutoffTime) {
                recentOrders.add(order);
            }
        }
        
        // Sắp xếp theo thời gian mới nhất
        recentOrders.sort((o1, o2) -> o2.getOrderDate().compareTo(o1.getOrderDate()));
        
        // Giới hạn 10 đơn hàng gần nhất
        return recentOrders.size() > 10 ? recentOrders.subList(0, 10) : recentOrders;
    }
    
    private List<User> getRecentUsers(List<User> allUsers, int days) {
        // Vì User model không có trường thời gian tạo, 
        // chúng ta sẽ giả định 10 user cuối cùng là mới nhất
        List<User> recentUsers = new ArrayList<>();
        int startIndex = Math.max(0, allUsers.size() - 10);
        
        for (int i = startIndex; i < allUsers.size(); i++) {
            recentUsers.add(allUsers.get(i));
        }
        
        return recentUsers;
    }
    
    private List<Product> getRecentProducts(List<Product> allProducts, int days) {
        // Vì Product model không có trường thời gian cập nhật,
        // chúng ta sẽ giả định 10 sản phẩm cuối cùng là mới nhất
        List<Product> recentProducts = new ArrayList<>();
        int startIndex = Math.max(0, allProducts.size() - 10);
        
        for (int i = startIndex; i < allProducts.size(); i++) {
            recentProducts.add(allProducts.get(i));
        }
        
        return recentProducts;
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doGet(request, response);
    }
} 