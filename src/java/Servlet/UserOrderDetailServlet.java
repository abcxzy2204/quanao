package Servlet;

import dal.OrderDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.Order;
import model.User;

import java.io.IOException;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet(name="UserOrderDetailServlet", urlPatterns={"/user-order-detail"})
public class UserOrderDetailServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedInUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=Vui lòng đăng nhập để xem đơn hàng.");
            return;
        }
        
        User user = (User) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=Thông tin người dùng không hợp lệ.");
            return;
        }
        
        String orderIdParam = request.getParameter("id");
        if (orderIdParam == null || orderIdParam.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/user-orders?error=Mã đơn hàng không hợp lệ.");
            return;
        }
        
        try {
            int orderId = Integer.parseInt(orderIdParam);
            OrderDAO orderDAO = new OrderDAO();
            Order order = orderDAO.getOrderById(orderId);
            
            if (order == null) {
                response.sendRedirect(request.getContextPath() + "/user-orders?error=Không tìm thấy đơn hàng.");
                return;
            }
            
            // Kiểm tra xem đơn hàng có thuộc về user hiện tại không
            if (order.getUserId() != user.getUserId()) {
                response.sendRedirect(request.getContextPath() + "/user-orders?error=Bạn không có quyền xem đơn hàng này.");
                return;
            }
            
            request.setAttribute("order", order);
            request.setAttribute("user", user);
            
            request.getRequestDispatcher("/user-order-detail.jsp").forward(request, response);
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/user-orders?error=Mã đơn hàng không hợp lệ.");
        } catch (Exception ex) {
            Logger.getLogger(UserOrderDetailServlet.class.getName()).log(Level.SEVERE, null, ex);
        } 
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
} 