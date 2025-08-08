package Servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.sql.SQLException;

import utils.DBUtils;
import org.mindrot.jbcrypt.BCrypt;
import model.User;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        Connection conn = null;
        PreparedStatement pst = null;
        ResultSet rs = null;

        try {
            conn = DBUtils.getConnection();
            String sql = "SELECT user_id, username, full_name, email, password, role FROM users WHERE username = ? OR email = ?";
            pst = conn.prepareStatement(sql);
            pst.setString(1, username);
            pst.setString(2, username);
            rs = pst.executeQuery();

            if (rs.next()) {
                int userId = rs.getInt("user_id");
                String storedHashedPassword = rs.getString("password");
                String userRole = rs.getString("role");
                String actualUsername = rs.getString("username");
                String fullName = rs.getString("full_name");
                String email = rs.getString("email");

                // Kiểm tra xem mật khẩu có được hash bằng BCrypt không
                boolean isPasswordValid = false;
                
                if (storedHashedPassword != null && storedHashedPassword.startsWith("$2a$")) {
                    // Mật khẩu đã được hash bằng BCrypt
                    isPasswordValid = BCrypt.checkpw(password, storedHashedPassword);
                } else {
                    // Mật khẩu cũ (plain text hoặc hash khác) - so sánh trực tiếp
                    isPasswordValid = password.equals(storedHashedPassword);
                }

                if (isPasswordValid) {
                    HttpSession session = request.getSession();
                    
                    // Tạo đối tượng User và lưu vào session
                    User user = new User();
                    user.setUserId(userId);
                    user.setUsername(actualUsername);
                    user.setFullName(fullName);
                    user.setEmail(email);
                    user.setRole(userRole);
                    
                    session.setAttribute("user", user);
                    session.setAttribute("userId", userId);
                    session.setAttribute("loggedInUser", actualUsername);
                    session.setAttribute("fullName", fullName);
                    session.setAttribute("userRole", userRole);

                    if ("admin".equals(userRole)) {
                        session.setAttribute("isAdmin", true);
                        response.sendRedirect(request.getContextPath() + "/AdminDashboardServlet");
                    } else {
                        session.setAttribute("isAdmin", false);
                        response.sendRedirect(request.getContextPath() + "/home");
                    }
                } else {
                    request.setAttribute("error", "Tên đăng nhập hoặc mật khẩu không chính xác.");
                    request.getRequestDispatcher("/taikhoan.jsp").forward(request, response);
                }
            } else {
                request.setAttribute("error", "Tên đăng nhập hoặc mật khẩu không chính xác.");
                request.getRequestDispatcher("/taikhoan.jsp").forward(request, response);
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Lỗi cơ sở dữ liệu trong quá trình đăng nhập: " + e.getMessage());
            request.getRequestDispatcher("/taikhoan.jsp").forward(request, response);
        } catch (ServletException | IOException e) {
            request.setAttribute("error", "Đã xảy ra lỗi hệ thống. Vui lòng thử lại sau.");
            request.getRequestDispatcher("/taikhoan.jsp").forward(request, response);
        } finally {
            DBUtils.close(conn, pst, rs);
        }
    }
}