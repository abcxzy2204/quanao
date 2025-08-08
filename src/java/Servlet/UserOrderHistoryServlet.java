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
import java.util.List;

@WebServlet(name="UserOrderHistoryServlet", urlPatterns={"/user-orders"})
public class UserOrderHistoryServlet extends HttpServlet {
    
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
        
        try {
            OrderDAO orderDAO = new OrderDAO();
            List<Order> userOrders = orderDAO.getOrdersByUserId(user.getUserId());
            
            // Lấy thông báo từ session nếu có
            String message = (String) session.getAttribute("message");
            String messageType = (String) session.getAttribute("messageType");
            
            if (message != null) {
                request.setAttribute("message", message);
                request.setAttribute("messageType", messageType);
                session.removeAttribute("message");
                session.removeAttribute("messageType");
            }
            
            request.setAttribute("orders", userOrders);
            request.setAttribute("user", user);
            
            request.getRequestDispatcher("/user-orders.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Có lỗi xảy ra khi tải dữ liệu đơn hàng: " + e.getMessage());
            request.getRequestDispatcher("/user-orders.jsp").forward(request, response);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
} 