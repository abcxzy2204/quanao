package Servlet;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/LogoutServlet")
public class LogoutServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false); // Không tạo session mới nếu chưa có
        if (session != null) {
            // Xóa các thuộc tính session liên quan đến người dùng để đảm bảo sạch sẽ
            // Điều này là cần thiết nếu bạn muốn kiểm soát chi tiết hơn thay vì chỉ invalidate()
            session.removeAttribute("loggedInUser");
            session.removeAttribute("fullName"); // <-- Đảm bảo xóa thuộc tính fullName
            session.removeAttribute("userRole");
            session.removeAttribute("isAdmin");   // <-- Đảm bảo xóa thuộc tính isAdmin
            
            session.invalidate(); // Hủy bỏ toàn bộ session
        }
        // Chuyển hướng về trang đăng nhập chung
        response.sendRedirect(request.getContextPath() + "/taikhoan.jsp");
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doGet(request, response);
    }
}