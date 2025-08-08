package Servlet;

import dal.OrderDAO;
import dal.ProductDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import model.OrderItem;
import model.Product;

@WebServlet(name="CancelOrderServlet", urlPatterns={"/CancelOrderServlet"})
public class CancelOrderServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedInUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=Vui lòng đăng nhập để hủy đơn hàng.");
            return;
        }
        String orderIdStr = request.getParameter("orderId");
        if (orderIdStr == null) {
            response.sendRedirect(request.getContextPath() + "/user-orders?error=Thiếu thông tin đơn hàng.");
            return;
        }
        try {
            int orderId = Integer.parseInt(orderIdStr);
            OrderDAO orderDAO = new OrderDAO();
            boolean success = orderDAO.updateOrderStatus(orderId, "Cancelled");
            if (success) {
                // --- Bắt đầu hoàn trả số lượng sản phẩm về kho ---
                ProductDAO productDAO = new ProductDAO();
                java.util.List<OrderItem> orderItems = orderDAO.getOrderItemsByOrderId(orderId);
                for (OrderItem item : orderItems) {
                    int productId = item.getProductId();
                    int quantityToReturn = item.getQuantity();
                    Product product = productDAO.getProductById(productId);
                    if (product != null) {
                        int newQuantity = product.getSoluongtonkho() + quantityToReturn;
                        productDAO.updateProductQuantity(productId, newQuantity);
                    }
                }
                // --- Kết thúc hoàn trả số lượng sản phẩm về kho ---
                session.setAttribute("message", "Đơn hàng đã được hủy thành công.");
                session.setAttribute("messageType", "success");
            } else {
                session.setAttribute("message", "Không thể hủy đơn hàng. Vui lòng thử lại.");
                session.setAttribute("messageType", "error");
            }
        } catch (Exception e) {
            e.printStackTrace();
            session.setAttribute("message", "Lỗi khi hủy đơn hàng: " + e.getMessage());
            session.setAttribute("messageType", "error");
        }
        response.sendRedirect(request.getContextPath() + "/user-orders");
    }
} 