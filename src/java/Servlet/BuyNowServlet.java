package Servlet; // Đảm bảo package name này khớp với cấu trúc của bạn

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

// Import các lớp Model của bạn
import model.Product;
import model.User;
import model.Order;
import model.OrderItem;

// Import các lớp DAO của bạn (đảm bảo chúng tồn tại trong package dal)
import dal.ProductDAO;
import dal.OrderDAO;
import utils.DBUtils;

import java.io.IOException;
import java.util.Date; // Để lấy ngày hiện tại cho đơn hàng
import java.sql.SQLException; // Import SQLException nếu bạn bắt lỗi SQL riêng biệt
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@WebServlet("/BuyNowServlet")
public class BuyNowServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    
    // Khai báo các DAO (Data Access Object)
    // Khởi tạo chúng trong init() hoặc trực tiếp ở đây nếu không có logic khởi tạo phức tạp
    private ProductDAO productDAO;
    private OrderDAO orderDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        // Khởi tạo các DAO thật sự của bạn ở đây
        // Đảm bảo các lớp ProductDAO và OrderDAO có constructor mặc định hoặc bạn truyền tham số phù hợp
        productDAO = new ProductDAO();
        orderDAO = new OrderDAO();
        System.out.println("BuyNowServlet initialized successfully");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        System.out.println("=== BuyNowServlet: doPost called ===");
        System.out.println("Request URI: " + request.getRequestURI());
        System.out.println("Request method: " + request.getMethod());
        
        HttpSession session = request.getSession();
        System.out.println("Session ID: " + session.getId());
        
        // Kiểm tra đăng nhập
        if (session.getAttribute("loggedInUser") == null) {
            System.out.println("User not logged in, redirecting to dangky.jsp");
            response.sendRedirect("dangky.jsp");
            return;
        }
        System.out.println("User logged in: " + session.getAttribute("loggedInUser"));
        
        // Kiểm tra xem có phải mua ngay một sản phẩm hay không
        String productIdParam = request.getParameter("productId");
        String quantityParam = request.getParameter("quantity");
        
        if (productIdParam != null && quantityParam != null) {
            // Mua ngay một sản phẩm
            handleBuyNow(request, response, session, productIdParam, quantityParam);
        } else {
            // Mua từ giỏ hàng
            handleCartCheckout(request, response, session);
        }
    }
    
    private void handleBuyNow(HttpServletRequest request, HttpServletResponse response, HttpSession session, String productIdParam, String quantityParam) throws ServletException, IOException {
        try {
            int productId = Integer.parseInt(productIdParam);
            int quantity = Integer.parseInt(quantityParam);
            
            // Lấy thông tin sản phẩm
            Product product = productDAO.getProductById(productId);
            if (product == null) {
                request.setAttribute("message", "Không tìm thấy sản phẩm!");
                request.getRequestDispatcher("sp1.jsp").forward(request, response);
                return;
            }
            
            // Kiểm tra số lượng tồn kho
            if (quantity > product.getSoluongtonkho()) {
                request.setAttribute("message", "Số lượng vượt quá tồn kho!");
                request.getRequestDispatcher("sp1.jsp").forward(request, response);
                return;
            }
            
            // Tính tổng tiền
            double total = product.getGia() * quantity;
            
            // Lưu thông tin sản phẩm vào session để checkout
            session.setAttribute("buyNowProduct", product);
            session.setAttribute("buyNowQuantity", quantity);
            session.setAttribute("buyNowTotal", total);
            
            // Chuyển đến trang checkout
            response.sendRedirect("checkout.jsp?buyNow=true");
            
        } catch (NumberFormatException e) {
            request.setAttribute("message", "Thông tin sản phẩm không hợp lệ!");
            request.getRequestDispatcher("sp1.jsp").forward(request, response);
        } catch (Exception e) {
            System.out.println("Error in handleBuyNow: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("message", "Có lỗi xảy ra: " + e.getMessage());
            request.getRequestDispatcher("sp1.jsp").forward(request, response);
        }
    }
    
    private void handleCartCheckout(HttpServletRequest request, HttpServletResponse response, HttpSession session) throws ServletException, IOException {
        // Kiểm tra xem có phải mua ngay hay không
        Product buyNowProduct = (Product) session.getAttribute("buyNowProduct");
        Integer buyNowQuantity = (Integer) session.getAttribute("buyNowQuantity");
        Double buyNowTotal = (Double) session.getAttribute("buyNowTotal");
        
        boolean isBuyNow = buyNowProduct != null && buyNowQuantity != null && buyNowTotal != null;
        
        if (isBuyNow) {
            // Xử lý mua ngay
            handleBuyNowCheckout(request, response, session, buyNowProduct, buyNowQuantity, buyNowTotal);
            return;
        }
        
        // Lấy cart từ session
        Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
        if (cart == null || cart.isEmpty()) {
            System.out.println("Cart is empty, redirecting to cart.jsp");
            response.sendRedirect("cart.jsp");
            return;
        }
        System.out.println("Cart size: " + cart.size());

        // Lấy thông tin khách hàng từ form
        String customerName = request.getParameter("customerName");
        String customerPhone = request.getParameter("customerPhone");
        String shippingAddress = request.getParameter("shippingAddress");
        String notes = request.getParameter("notes");

        System.out.println("Form data received:");
        System.out.println("CustomerName: " + customerName);
        System.out.println("CustomerPhone: " + customerPhone);
        System.out.println("ShippingAddress: " + shippingAddress);
        System.out.println("Notes: " + notes);

        // Kiểm tra dữ liệu bắt buộc
        if (customerName == null || customerName.trim().isEmpty() ||
            customerPhone == null || customerPhone.trim().isEmpty() ||
            shippingAddress == null || shippingAddress.trim().isEmpty()) {
            System.out.println("Missing required fields, forwarding back to checkout.jsp");
            request.setAttribute("message", "Vui lòng điền đầy đủ thông tin bắt buộc!");
            request.getRequestDispatcher("checkout.jsp").forward(request, response);
            return;
        }

        // Lấy userId từ session
        Integer userId = (Integer) session.getAttribute("userId");
        if (userId == null) {
            System.out.println("UserId is null, trying to get from database...");
            // Thử lấy userId từ database dựa trên username
            try {
                String username = (String) session.getAttribute("loggedInUser");
                if (username != null) {
                    // Tạo connection để lấy userId
                    Connection conn = null;
                    PreparedStatement pst = null;
                    ResultSet rs = null;
                    try {
                        conn = DBUtils.getConnection();
                        String sql = "SELECT user_id FROM users WHERE username = ?";
                        pst = conn.prepareStatement(sql);
                        pst.setString(1, username);
                        rs = pst.executeQuery();
                        
                        if (rs.next()) {
                            userId = rs.getInt("user_id");
                            session.setAttribute("userId", userId);
                            System.out.println("Retrieved userId from database: " + userId);
                        } else {
                            System.out.println("User not found in database, setting userId to 0");
                            userId = 0;
                        }
                    } finally {
                        DBUtils.close(conn, pst, rs);
                    }
                } else {
                    System.out.println("Username is null, setting userId to 0");
                    userId = 0;
                }
            } catch (Exception e) {
                System.out.println("Error getting userId from database: " + e.getMessage());
                userId = 0;
            }
        }
        System.out.println("Final userId: " + userId);

        try {
            // Tính tổng tiền và tạo danh sách sản phẩm
            double total = 0;
            List<OrderItem> orderItems = new ArrayList<>();
            
            for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
                int productId = entry.getKey();
                int quantity = entry.getValue();
                
                Product product = productDAO.getProductById(productId);
                if (product != null) {
                    double price = product.getGia();
                    total += price * quantity;
                    
                    // Tạo OrderItem
                    OrderItem orderItem = new OrderItem();
                    orderItem.setProductId(productId);
                    orderItem.setQuantity(quantity);
                    orderItem.setPrice(price);
                    orderItems.add(orderItem);
                    
                    System.out.println("Product: " + product.getTenSanPham() + ", Qty: " + quantity + ", Price: " + price);
                }
            }

            System.out.println("Total amount: " + total);

            // Tạo đơn hàng mới
            Order order = new Order();
            order.setUserId(userId);
            order.setOrderDate(new Date());
            order.setTotalAmount(total);
            order.setStatus("Pending");
            order.setShippingAddress(shippingAddress);
            order.setCustomerName(customerName);
            order.setCustomerPhone(customerPhone);
            order.setNotes(notes);

            // Lưu đơn hàng vào database
            System.out.println("Saving order to database...");
            int orderId = orderDAO.addOrder(order);
            System.out.println("Order ID returned: " + orderId);
            
            if (orderId > 0) {
                // Lưu từng sản phẩm trong đơn hàng
                for (OrderItem orderItem : orderItems) {
                    orderItem.setOrderId(orderId);
                    orderDAO.addOrderItem(orderItem);
                }
                
                // Giảm số lượng tồn kho cho từng sản phẩm
                System.out.println("Updating product stock...");
                for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
                    int productId = entry.getKey();
                    int quantity = entry.getValue();
                    
                    try {
                        Connection conn = DBUtils.getConnection();
                        String updateSql = "UPDATE san_pham SET so_luong_ton_kho = so_luong_ton_kho - ? WHERE id = ?";
                        PreparedStatement pst = conn.prepareStatement(updateSql);
                        pst.setInt(1, quantity);
                        pst.setInt(2, productId);
                        
                        int updatedRows = pst.executeUpdate();
                        System.out.println("Updated stock for product " + productId + ": -" + quantity + " units. Rows affected: " + updatedRows);
                        
                        DBUtils.close(conn, pst, null);
                    } catch (Exception e) {
                        System.out.println("Error updating stock for product " + productId + ": " + e.getMessage());
                    }
                }
                
                // Xóa giỏ hàng sau khi đặt hàng thành công
                session.removeAttribute("cart");
                
                System.out.println("Order saved successfully, redirecting to thankyou.jsp with orderId: " + orderId);
                // Thông báo thành công
                response.sendRedirect("thankyou.jsp?orderId=" + orderId);
            } else {
                System.out.println("Failed to save order");
                request.setAttribute("message", "Có lỗi xảy ra khi đặt hàng. Vui lòng thử lại.");
                request.getRequestDispatcher("checkout.jsp").forward(request, response);
            }
        } catch (Exception e) {
            // In stacktrace lỗi ra console
            System.out.println("Exception occurred: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("message", "Lỗi hệ thống: " + e.getMessage());
            request.getRequestDispatcher("checkout.jsp").forward(request, response);
        }
    }
    
    private void handleBuyNowCheckout(HttpServletRequest request, HttpServletResponse response, HttpSession session, Product product, int quantity, double total) throws ServletException, IOException {
        // Lấy thông tin khách hàng từ form
        String customerName = request.getParameter("customerName");
        String customerPhone = request.getParameter("customerPhone");
        String shippingAddress = request.getParameter("shippingAddress");
        String notes = request.getParameter("notes");

        System.out.println("Buy Now Form data received:");
        System.out.println("CustomerName: " + customerName);
        System.out.println("CustomerPhone: " + customerPhone);
        System.out.println("ShippingAddress: " + shippingAddress);
        System.out.println("Notes: " + notes);

        // Kiểm tra dữ liệu bắt buộc
        if (customerName == null || customerName.trim().isEmpty() ||
            customerPhone == null || customerPhone.trim().isEmpty() ||
            shippingAddress == null || shippingAddress.trim().isEmpty()) {
            System.out.println("Missing required fields, forwarding back to checkout.jsp");
            request.setAttribute("message", "Vui lòng điền đầy đủ thông tin bắt buộc!");
            request.getRequestDispatcher("checkout.jsp").forward(request, response);
            return;
        }

        // Lấy userId từ session
        Integer userId = (Integer) session.getAttribute("userId");
        if (userId == null) {
            System.out.println("UserId is null, trying to get from database...");
            try {
                String username = (String) session.getAttribute("loggedInUser");
                if (username != null) {
                    Connection conn = null;
                    PreparedStatement pst = null;
                    ResultSet rs = null;
                    try {
                        conn = DBUtils.getConnection();
                        String sql = "SELECT user_id FROM users WHERE username = ?";
                        pst = conn.prepareStatement(sql);
                        pst.setString(1, username);
                        rs = pst.executeQuery();
                        
                        if (rs.next()) {
                            userId = rs.getInt("user_id");
                            session.setAttribute("userId", userId);
                            System.out.println("Retrieved userId from database: " + userId);
                        } else {
                            System.out.println("User not found in database, setting userId to 0");
                            userId = 0;
                        }
                    } finally {
                        DBUtils.close(conn, pst, rs);
                    }
                } else {
                    System.out.println("Username is null, setting userId to 0");
                    userId = 0;
                }
            } catch (Exception e) {
                System.out.println("Error getting userId from database: " + e.getMessage());
                userId = 0;
            }
        }

        try {
            // Tạo OrderItem cho sản phẩm mua ngay
            List<OrderItem> orderItems = new ArrayList<>();
            OrderItem orderItem = new OrderItem();
            orderItem.setProductId(product.getId());
            orderItem.setQuantity(quantity);
            orderItem.setPrice(product.getGia());
            orderItems.add(orderItem);

            // Tạo đơn hàng mới
            Order order = new Order();
            order.setUserId(userId);
            order.setOrderDate(new Date());
            order.setTotalAmount(total);
            order.setStatus("Pending");
            order.setShippingAddress(shippingAddress);
            order.setCustomerName(customerName);
            order.setCustomerPhone(customerPhone);
            order.setNotes(notes);

            // Lưu đơn hàng vào database
            System.out.println("Saving buy now order to database...");
            int orderId = orderDAO.addOrder(order);
            System.out.println("Order ID returned: " + orderId);
            
            if (orderId > 0) {
                // Lưu sản phẩm trong đơn hàng
                for (OrderItem item : orderItems) {
                    item.setOrderId(orderId);
                    orderDAO.addOrderItem(item);
                }
                
                // Giảm số lượng tồn kho
                System.out.println("Updating product stock for buy now...");
                try {
                    Connection conn = DBUtils.getConnection();
                    String updateSql = "UPDATE san_pham SET so_luong_ton_kho = so_luong_ton_kho - ? WHERE id = ?";
                    PreparedStatement pst = conn.prepareStatement(updateSql);
                    pst.setInt(1, quantity);
                    pst.setInt(2, product.getId());
                    
                    int updatedRows = pst.executeUpdate();
                    System.out.println("Updated stock for product " + product.getId() + ": -" + quantity + " units. Rows affected: " + updatedRows);
                    
                    DBUtils.close(conn, pst, null);
                } catch (Exception e) {
                    System.out.println("Error updating stock for product " + product.getId() + ": " + e.getMessage());
                }
                
                // Xóa thông tin mua ngay khỏi session
                session.removeAttribute("buyNowProduct");
                session.removeAttribute("buyNowQuantity");
                session.removeAttribute("buyNowTotal");
                
                System.out.println("Buy now order saved successfully, redirecting to thankyou.jsp with orderId: " + orderId);
                response.sendRedirect("thankyou.jsp?orderId=" + orderId);
            } else {
                System.out.println("Failed to save buy now order");
                request.setAttribute("message", "Có lỗi xảy ra khi đặt hàng. Vui lòng thử lại.");
                request.getRequestDispatcher("checkout.jsp").forward(request, response);
            }
        } catch (Exception e) {
            System.out.println("Exception occurred in buy now: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("message", "Lỗi hệ thống: " + e.getMessage());
            request.getRequestDispatcher("checkout.jsp").forward(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        System.out.println("=== BuyNowServlet: doGet called ===");
        response.setContentType("text/html;charset=UTF-8");
        response.getWriter().println("<h1>BuyNowServlet is working!</h1>");
        response.getWriter().println("<p>Servlet is accessible</p>");
    }
}
