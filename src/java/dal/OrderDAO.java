// Trong thư mục dal của bạn, ví dụ: src/main/java/dal/OrderDAO.java
package dal;

import model.Order;
import model.OrderItem;
import model.User;
import model.Product;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class OrderDAO extends DBContext { // Đảm bảo kế thừa từ DBContext

    // Thêm một đơn hàng mới và trả về ID của đơn hàng đó
    public int addOrder(Order order) throws SQLException, Exception {
        String query = "INSERT INTO Orders (userId, orderDate, totalAmount, status, shippingAddress, customerName, customerPhone) VALUES (?, ?, ?, ?, ?, ?, ?)";
        int orderId = -1;
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(query, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, order.getUserId());
            ps.setTimestamp(2, new Timestamp(order.getOrderDate().getTime()));
            ps.setDouble(3, order.getTotalAmount());
            ps.setString(4, order.getStatus());
            ps.setString(5, order.getShippingAddress());
            ps.setString(6, order.getCustomerName());
            ps.setString(7, order.getCustomerPhone());

            int rowsAffected = ps.executeUpdate();

            if (rowsAffected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        orderId = rs.getInt(1);
                    }
                }
            }
        }
        return orderId;
    }

    // Thêm một chi tiết đơn hàng
    public boolean addOrderItem(OrderItem item) throws SQLException, Exception {
        String query = "INSERT INTO OrderItems (orderId, productId, quantity, price) VALUES (?, ?, ?, ?)";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {
            ps.setInt(1, item.getOrderId());
            ps.setInt(2, item.getProductId());
            ps.setInt(3, item.getQuantity());
            ps.setDouble(4, item.getPrice());
            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
        }
    }

    // Lấy tất cả đơn hàng (cho admin)
    public List<Order> getAllOrders() throws SQLException, Exception {
        List<Order> orders = new ArrayList<>();
        String query = "SELECT o.*, u.username, u.email FROM Orders o " +
                      "LEFT JOIN Users u ON o.userId = u.user_id " +
                      "ORDER BY o.orderDate DESC";
        
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                Order order = new Order();
                order.setId(rs.getInt("id"));
                order.setUserId(rs.getInt("userId"));
                order.setOrderDate(rs.getTimestamp("orderDate"));
                order.setTotalAmount(rs.getDouble("totalAmount"));
                order.setStatus(rs.getString("status"));
                order.setShippingAddress(rs.getString("shippingAddress"));
                order.setCustomerName(rs.getString("customerName"));
                order.setCustomerPhone(rs.getString("customerPhone"));
                order.setCustomerUsername(rs.getString("username"));
                order.setCustomerEmail(rs.getString("email"));
                
                // Lấy chi tiết đơn hàng
                order.setItems(getOrderItemsByOrderId(order.getId()));
                
                orders.add(order);
            }
        }
        return orders;
    }

    // Lấy đơn hàng theo ID
    public Order getOrderById(int orderId) throws SQLException, Exception {
        String query = "SELECT o.*, u.username, u.email FROM Orders o " +
                      "LEFT JOIN Users u ON o.userId = u.user_id " +
                      "WHERE o.id = ?";
        
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {
            ps.setInt(1, orderId);
            
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Order order = new Order();
                    order.setId(rs.getInt("id"));
                    order.setUserId(rs.getInt("userId"));
                    order.setOrderDate(rs.getTimestamp("orderDate"));
                    order.setTotalAmount(rs.getDouble("totalAmount"));
                    order.setStatus(rs.getString("status"));
                    order.setShippingAddress(rs.getString("shippingAddress"));
                    order.setCustomerName(rs.getString("customerName"));
                    order.setCustomerPhone(rs.getString("customerPhone"));
                    order.setCustomerUsername(rs.getString("username"));
                    order.setCustomerEmail(rs.getString("email"));
                    
                    // Lấy chi tiết đơn hàng
                    order.setItems(getOrderItemsByOrderId(order.getId()));
                    
                    return order;
                }
            }
        }
        return null;
    }

    // Lấy đơn hàng theo user ID
    public List<Order> getOrdersByUserId(int userId) throws SQLException, Exception {
        List<Order> orders = new ArrayList<>();
        String query = "SELECT * FROM Orders WHERE userId = ? ORDER BY orderDate DESC";
        
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {
            ps.setInt(1, userId);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order order = new Order();
                    order.setId(rs.getInt("id"));
                    order.setUserId(rs.getInt("userId"));
                    order.setOrderDate(rs.getTimestamp("orderDate"));
                    order.setTotalAmount(rs.getDouble("totalAmount"));
                    order.setStatus(rs.getString("status"));
                    order.setShippingAddress(rs.getString("shippingAddress"));
                    order.setCustomerName(rs.getString("customerName"));
                    order.setCustomerPhone(rs.getString("customerPhone"));
                    
                    // Lấy chi tiết đơn hàng
                    order.setItems(getOrderItemsByOrderId(order.getId()));
                    
                    orders.add(order);
                }
            }
        }
        return orders;
    }

    // Lấy chi tiết đơn hàng theo order ID
    public List<OrderItem> getOrderItemsByOrderId(int orderId) throws SQLException, Exception {
        List<OrderItem> items = new ArrayList<>();
        String query = "SELECT oi.*, sp.ten_san_pham as productName, sp.duong_dan_hinh_anh as productImage " +
                      "FROM OrderItems oi " +
                      "LEFT JOIN san_pham sp ON oi.productId = sp.id " +
                      "WHERE oi.orderId = ?";
        
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {
            ps.setInt(1, orderId);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderItem item = new OrderItem();
                    item.setId(rs.getInt("id"));
                    item.setOrderId(rs.getInt("orderId"));
                    item.setProductId(rs.getInt("productId"));
                    item.setQuantity(rs.getInt("quantity"));
                    item.setPrice(rs.getDouble("price"));
                    item.setProductName(rs.getString("productName"));
                    item.setProductImage(rs.getString("productImage"));
                    
                    items.add(item);
                }
            }
        }
        return items;
    }

    // Cập nhật trạng thái đơn hàng
    public boolean updateOrderStatus(int orderId, String newStatus) throws SQLException, Exception {
        String query = "UPDATE Orders SET status = ? WHERE id = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {
            ps.setString(1, newStatus);
            ps.setInt(2, orderId);
            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
        }
    }

    // Lấy đơn hàng theo trạng thái
    public List<Order> getOrdersByStatus(String status) throws SQLException, Exception {
        List<Order> orders = new ArrayList<>();
        String query = "SELECT o.*, u.username, u.email FROM Orders o " +
                      "LEFT JOIN Users u ON o.userId = u.user_id " +
                      "WHERE o.status = ? " +
                      "ORDER BY o.orderDate DESC";
        
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {
            ps.setString(1, status);
            
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order order = new Order();
                    order.setId(rs.getInt("id"));
                    order.setUserId(rs.getInt("userId"));
                    order.setOrderDate(rs.getTimestamp("orderDate"));
                    order.setTotalAmount(rs.getDouble("totalAmount"));
                    order.setStatus(rs.getString("status"));
                    order.setShippingAddress(rs.getString("shippingAddress"));
                    order.setCustomerName(rs.getString("customerName"));
                    order.setCustomerPhone(rs.getString("customerPhone"));
                    order.setCustomerUsername(rs.getString("username"));
                    order.setCustomerEmail(rs.getString("email"));
                    
                    orders.add(order);
                }
            }
        }
        return orders;
    }

    // Cập nhật thông tin đơn hàng
    public boolean updateOrder(Order order) throws SQLException, Exception {
        String query = "UPDATE Orders SET orderDate = ?, status = ?, totalAmount = ?, " +
                      "customerName = ?, customerPhone = ?, shippingAddress = ?, " +
                      "trackingNumber = ?, shippedDate = ?, notes = ? WHERE id = ?";
        
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {
            ps.setTimestamp(1, new Timestamp(order.getOrderDate().getTime()));
            ps.setString(2, order.getStatus());
            ps.setDouble(3, order.getTotalAmount());
            ps.setString(4, order.getCustomerName());
            ps.setString(5, order.getCustomerPhone());
            ps.setString(6, order.getShippingAddress());
            ps.setString(7, order.getTrackingNumber());
            
            if (order.getShippedDate() != null) {
                ps.setTimestamp(8, new Timestamp(order.getShippedDate().getTime()));
            } else {
                ps.setNull(8, java.sql.Types.TIMESTAMP);
            }
            
            ps.setString(9, order.getNotes());
            ps.setInt(10, order.getId());
            
            int rowsAffected = ps.executeUpdate();
            return rowsAffected > 0;
        }
    }

    // Thống kê đơn hàng
    public OrderStatistics getOrderStatistics() throws SQLException, Exception {
        OrderStatistics stats = new OrderStatistics();
        
        // Tổng số đơn hàng
        String totalQuery = "SELECT COUNT(*) as total FROM Orders";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(totalQuery);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                stats.setTotalOrders(rs.getInt("total"));
            }
        }
        
        // Đơn hàng theo trạng thái
        String statusQuery = "SELECT status, COUNT(*) as count FROM Orders GROUP BY status";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(statusQuery);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String status = rs.getString("status");
                int count = rs.getInt("count");
                stats.addStatusCount(status, count);
            }
        }
        
        // Tổng doanh thu
        String revenueQuery = "SELECT SUM(totalAmount) as totalRevenue FROM Orders WHERE status = 'Delivered'";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(revenueQuery);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                stats.setTotalRevenue(rs.getDouble("totalRevenue"));
            }
        }
        
        return stats;
    }

    // Inner class để thống kê
    public static class OrderStatistics {
        private int totalOrders;
        private double totalRevenue;
        private final java.util.Map<String, Integer> statusCounts = new java.util.HashMap<>();
        
        public int getTotalOrders() { return totalOrders; }
        public void setTotalOrders(int totalOrders) { this.totalOrders = totalOrders; }
        
        public double getTotalRevenue() { return totalRevenue; }
        public void setTotalRevenue(double totalRevenue) { this.totalRevenue = totalRevenue; }
        
        public java.util.Map<String, Integer> getStatusCounts() { return statusCounts; }
        public void addStatusCount(String status, int count) { statusCounts.put(status, count); }
    }
}