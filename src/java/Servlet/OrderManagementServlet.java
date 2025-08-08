package Servlet;

import dal.OrderDAO;
import dal.OrderDAO.OrderStatistics;
import model.Order;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.Date;
import java.util.List;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/OrderManagementServlet")
public class OrderManagementServlet extends HttpServlet {
    private OrderDAO orderDAO;

    @Override
    public void init() throws ServletException {
        orderDAO = new OrderDAO();
    }

    /**
     * Kiểm tra quyền admin
     */
    private boolean isAdmin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("isAdmin") == null || !(Boolean) session.getAttribute("isAdmin")) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=Bạn không có quyền truy cập trang quản trị.");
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

        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        switch (action) {
            case "view":
            {
                try {
                    viewOrder(request, response);
                } catch (Exception ex) {
                    Logger.getLogger(OrderManagementServlet.class.getName()).log(Level.SEVERE, null, ex);
                }
            }
                break;

            case "edit":
            {
                try {
                    showEditForm(request, response);
                } catch (Exception ex) {
                    Logger.getLogger(OrderManagementServlet.class.getName()).log(Level.SEVERE, null, ex);
                }
            }
                break;

            default:
            {
                try {
                    listOrders(request, response);
                } catch (Exception ex) {
                    Logger.getLogger(OrderManagementServlet.class.getName()).log(Level.SEVERE, null, ex);
                }
            }
                break;

        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        if (!isAdmin(request, response)) {
            return;
        }

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        switch (action) {
            case "updateStatus":
            {
                try {
                    updateOrderStatus(request, response);
                } catch (Exception ex) {
                    Logger.getLogger(OrderManagementServlet.class.getName()).log(Level.SEVERE, null, ex);
                }
            }
                break;

            case "updateOrder":
            {
                try {
                    updateOrder(request, response);
                } catch (Exception ex) {
                    Logger.getLogger(OrderManagementServlet.class.getName()).log(Level.SEVERE, null, ex);
                }
            }
                break;

            case "filter":
            {
                try {
                    filterOrders(request, response);
                } catch (Exception ex) {
                    Logger.getLogger(OrderManagementServlet.class.getName()).log(Level.SEVERE, null, ex);
                }
            }
                break;

            default:
            {
                try {
                    listOrders(request, response);
                } catch (Exception ex) {
                    Logger.getLogger(OrderManagementServlet.class.getName()).log(Level.SEVERE, null, ex);
                }
            }
                break;

        }
    }

    /**
     * Hiển thị danh sách đơn hàng
     */
    private void listOrders(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException, Exception {
        try {
            List<Order> orders = orderDAO.getAllOrders();
            OrderStatistics stats = orderDAO.getOrderStatistics();
            
            request.setAttribute("orders", orders);
            request.setAttribute("stats", stats);
            
            request.getRequestDispatcher("/admin/manageOrders.jsp").forward(request, response);
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("message", "Lỗi khi tải danh sách đơn hàng: " + e.getMessage());
            request.setAttribute("messageType", "error");
            request.getRequestDispatcher("/admin/manageOrders.jsp").forward(request, response);
        }
    }

    /**
     * Xem chi tiết đơn hàng
     */
    private void viewOrder(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException, Exception {
        try {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            Order order = orderDAO.getOrderById(orderId);
            
            if (order != null) {
                request.setAttribute("order", order);
                request.getRequestDispatcher("/admin/viewOrder.jsp").forward(request, response);
            } else {
                request.getSession().setAttribute("message", "Không tìm thấy đơn hàng với ID: " + orderId);
                request.getSession().setAttribute("messageType", "error");
                response.sendRedirect(request.getContextPath() + "/OrderManagementServlet");
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("message", "ID đơn hàng không hợp lệ.");
            request.getSession().setAttribute("messageType", "error");
            response.sendRedirect(request.getContextPath() + "/OrderManagementServlet");
        } catch (SQLException e) {
            e.printStackTrace();
            request.getSession().setAttribute("message", "Lỗi khi tải thông tin đơn hàng: " + e.getMessage());
            request.getSession().setAttribute("messageType", "error");
            response.sendRedirect(request.getContextPath() + "/OrderManagementServlet");
        }
    }

    /**
     * Hiển thị form chỉnh sửa đơn hàng
     */
    private void showEditForm(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException, Exception {
        try {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            Order order = orderDAO.getOrderById(orderId);
            
            if (order != null) {
                request.setAttribute("order", order);
                request.getRequestDispatcher("/admin/editOrder.jsp").forward(request, response);
            } else {
                request.getSession().setAttribute("message", "Không tìm thấy đơn hàng với ID: " + orderId);
                request.getSession().setAttribute("messageType", "error");
                response.sendRedirect(request.getContextPath() + "/OrderManagementServlet");
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("message", "ID đơn hàng không hợp lệ.");
            request.getSession().setAttribute("messageType", "error");
            response.sendRedirect(request.getContextPath() + "/OrderManagementServlet");
        } catch (SQLException e) {
            e.printStackTrace();
            request.getSession().setAttribute("message", "Lỗi khi tải thông tin đơn hàng: " + e.getMessage());
            request.getSession().setAttribute("messageType", "error");
            response.sendRedirect(request.getContextPath() + "/OrderManagementServlet");
        }
    }

    /**
     * Cập nhật trạng thái đơn hàng
     */
    private void updateOrderStatus(HttpServletRequest request, HttpServletResponse response) throws IOException, Exception {
        try {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            String newStatus = request.getParameter("status");
            
            boolean success = orderDAO.updateOrderStatus(orderId, newStatus);
            
            if (success) {
                request.getSession().setAttribute("message", "Cập nhật trạng thái đơn hàng thành công!");
                request.getSession().setAttribute("messageType", "success");
            } else {
                request.getSession().setAttribute("message", "Không thể cập nhật trạng thái đơn hàng.");
                request.getSession().setAttribute("messageType", "error");
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("message", "ID đơn hàng không hợp lệ.");
            request.getSession().setAttribute("messageType", "error");
        } catch (SQLException e) {
            e.printStackTrace();
            request.getSession().setAttribute("message", "Lỗi khi cập nhật trạng thái đơn hàng: " + e.getMessage());
            request.getSession().setAttribute("messageType", "error");
        }
        
        response.sendRedirect(request.getContextPath() + "/OrderManagementServlet");
    }

    /**
     * Lọc đơn hàng theo trạng thái
     */
    private void filterOrders(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException, Exception {
        try {
            String status = request.getParameter("status");
            List<Order> orders;
            
            if (status != null && !status.isEmpty() && !status.equals("all")) {
                orders = orderDAO.getOrdersByStatus(status);
            } else {
                orders = orderDAO.getAllOrders();
            }
            
            OrderStatistics stats = orderDAO.getOrderStatistics();
            
            request.setAttribute("orders", orders);
            request.setAttribute("stats", stats);
            request.setAttribute("selectedStatus", status);
            
            request.getRequestDispatcher("/admin/manageOrders.jsp").forward(request, response);
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("message", "Lỗi khi lọc đơn hàng: " + e.getMessage());
            request.setAttribute("messageType", "error");
            request.getRequestDispatcher("/admin/manageOrders.jsp").forward(request, response);
        }
    }

    /**
     * Cập nhật thông tin đơn hàng
     */
    private void updateOrder(HttpServletRequest request, HttpServletResponse response) throws IOException, Exception {
        try {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            String orderDateStr = request.getParameter("orderDate");
            String status = request.getParameter("status");
            double totalAmount = Double.parseDouble(request.getParameter("totalAmount"));
            String customerName = request.getParameter("customerName");
            String customerEmail = request.getParameter("customerEmail");
            String customerPhone = request.getParameter("customerPhone");
            String shippingAddress = request.getParameter("shippingAddress");
            String trackingNumber = request.getParameter("trackingNumber");
            String shippedDateStr = request.getParameter("shippedDate");
            String notes = request.getParameter("notes");
            
            // Parse dates
            java.text.SimpleDateFormat dateFormat = new java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
            Date orderDate = dateFormat.parse(orderDateStr);
            Date shippedDate = null;
            if (shippedDateStr != null && !shippedDateStr.isEmpty()) {
                try {
                    shippedDate = dateFormat.parse(shippedDateStr);
                } catch (java.text.ParseException pe) {
                    shippedDate = null;
                    System.err.println("Lỗi định dạng ngày giao hàng: " + pe.getMessage());
                }
            }
            
            // Create order object with updated data
            Order order = new Order();
            order.setId(orderId);
            order.setOrderDate(orderDate);
            order.setStatus(status);
            order.setTotalAmount(totalAmount);
            order.setCustomerName(customerName);
            order.setCustomerEmail(customerEmail);
            order.setCustomerPhone(customerPhone);
            order.setShippingAddress(shippingAddress);
            order.setTrackingNumber(trackingNumber);
            order.setShippedDate(shippedDate);
            order.setNotes(notes);
            
            // Update order in database
            boolean success = orderDAO.updateOrder(order);
            
            if (success) {
                request.getSession().setAttribute("message", "Cập nhật đơn hàng thành công!");
                request.getSession().setAttribute("messageType", "success");
            } else {
                request.getSession().setAttribute("message", "Không thể cập nhật đơn hàng.");
                request.getSession().setAttribute("messageType", "error");
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("message", "Dữ liệu không hợp lệ.");
            request.getSession().setAttribute("messageType", "error");
        } catch (java.text.ParseException e) {
            request.getSession().setAttribute("message", "Định dạng ngày tháng không hợp lệ.");
            request.getSession().setAttribute("messageType", "error");
        } catch (SQLException e) {
            e.printStackTrace();
            request.getSession().setAttribute("message", "Lỗi khi cập nhật đơn hàng: " + e.getMessage());
            request.getSession().setAttribute("messageType", "error");
        }
        
        response.sendRedirect(request.getContextPath() + "/OrderManagementServlet");
    }
    
    /**
     * Giảm tồn kho khi đơn hàng được giao thành công
     */
    private void updateStockForDeliveredOrder(int orderId) {
        try {
            // Lấy danh sách sản phẩm trong đơn hàng
            List<model.OrderItem> orderItems = orderDAO.getOrderItemsByOrderId(orderId);
            
            for (model.OrderItem item : orderItems) {
                try {
                    java.sql.Connection conn = utils.DBUtils.getConnection();
                    String updateSql = "UPDATE products SET so_luong = so_luong - ? WHERE product_id = ?";
                    java.sql.PreparedStatement pst = conn.prepareStatement(updateSql);
                    pst.setInt(1, item.getQuantity());
                    pst.setInt(2, item.getProductId());
                    
                    int updatedRows = pst.executeUpdate();
                    System.out.println("Updated stock for product " + item.getProductId() + ": -" + item.getQuantity() + " units. Rows affected: " + updatedRows);
                    
                    utils.DBUtils.close(conn, pst, null);
                } catch (Exception e) {
                    System.out.println("Error updating stock for product " + item.getProductId() + ": " + e.getMessage());
                }
            }
        } catch (Exception e) {
            System.out.println("Error getting order items for order " + orderId + ": " + e.getMessage());
        }
    }
    
    /**
     * Tăng lại tồn kho khi đơn hàng bị hủy giao hàng
     */
    private void restoreStockForOrder(int orderId) {
        try {
            // Lấy danh sách sản phẩm trong đơn hàng
            List<model.OrderItem> orderItems = orderDAO.getOrderItemsByOrderId(orderId);
            
            for (model.OrderItem item : orderItems) {
                try {
                    java.sql.Connection conn = utils.DBUtils.getConnection();
                    String updateSql = "UPDATE products SET so_luong = so_luong + ? WHERE product_id = ?";
                    java.sql.PreparedStatement pst = conn.prepareStatement(updateSql);
                    pst.setInt(1, item.getQuantity());
                    pst.setInt(2, item.getProductId());
                    
                    int updatedRows = pst.executeUpdate();
                    System.out.println("Restored stock for product " + item.getProductId() + ": +" + item.getQuantity() + " units. Rows affected: " + updatedRows);
                    
                    utils.DBUtils.close(conn, pst, null);
                } catch (Exception e) {
                    System.out.println("Error restoring stock for product " + item.getProductId() + ": " + e.getMessage());
                }
            }
        } catch (Exception e) {
            System.out.println("Error getting order items for order " + orderId + ": " + e.getMessage());
        }
    }
}