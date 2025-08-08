package Servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import model.User; // Import lớp User
import utils.DBUtils;
import org.mindrot.jbcrypt.BCrypt; // Import BCrypt

@WebServlet("/RegistrationServlet")
public class RegistrationServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8"); // Đảm bảo nhận tiếng Việt
        String username = request.getParameter("username").trim();
        String email = request.getParameter("email").trim();
        String fullName = request.getParameter("fullName").trim();
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        // Basic validation
        if (username.isEmpty() || email.isEmpty() || password.isEmpty() || confirmPassword.isEmpty()) {
            request.setAttribute("error", "Vui lòng điền đầy đủ thông tin bắt buộc.");
            request.getRequestDispatcher("/dangky.jsp").forward(request, response);
            return;
        }

        if (!password.equals(confirmPassword)) {
            request.setAttribute("error", "Mật khẩu và xác nhận mật khẩu không khớp.");
            request.getRequestDispatcher("/dangky.jsp").forward(request, response);
            return;
        }
        
        if (password.length() < 6) { // Yêu cầu mật khẩu ít nhất 6 ký tự
            request.setAttribute("error", "Mật khẩu phải có ít nhất 6 ký tự.");
            request.getRequestDispatcher("/dangky.jsp").forward(request, response);
            return;
        }

        Connection conn = null;
        PreparedStatement pst = null;
        ResultSet rs = null;

        try {
            conn = DBUtils.getConnection();
            
            // 1. Kiểm tra username hoặc email đã tồn tại chưa
            String checkSql = "SELECT COUNT(*) FROM users WHERE username = ? OR email = ?";
            pst = conn.prepareStatement(checkSql);
            pst.setString(1, username);
            pst.setString(2, email);
            rs = pst.executeQuery();
            if (rs.next() && rs.getInt(1) > 0) {
                request.setAttribute("error", "Tên đăng nhập hoặc Email đã tồn tại. Vui lòng chọn tên khác.");
                request.getRequestDispatcher("/dangky.jsp").forward(request, response);
                return;
            }
            DBUtils.close(null, pst, rs); // Đóng ps và rs của query kiểm tra

            // 2. Tiến hành đăng ký
            String insertSql = "INSERT INTO users (username, email, password, full_name, role) VALUES (?, ?, ?, ?, ?)";
            pst = conn.prepareStatement(insertSql);
            pst.setString(1, username);
            pst.setString(2, email);
            
            // === BƯỚC QUAN TRỌNG: Băm mật khẩu bằng BCrypt trước khi lưu vào DB ===
            String hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt());
            pst.setString(3, hashedPassword);
            
            pst.setString(4, fullName);
            pst.setString(5, "user"); // Mặc định role là 'user' cho tài khoản đăng ký
            
            int rowsAffected = pst.executeUpdate();

            if (rowsAffected > 0) {
                request.setAttribute("success", "Đăng ký tài khoản thành công! Vui lòng đăng nhập.");
                request.getRequestDispatcher("/taikhoan.jsp").forward(request, response);
            } else {
                request.setAttribute("error", "Đăng ký tài khoản thất bại. Vui lòng thử lại.");
                request.getRequestDispatcher("/dangky.jsp").forward(request, response);
            }

        } catch (SQLException e) {
            e.printStackTrace();
            // Xử lý lỗi SQL cụ thể như trùng lặp username/email nếu không dùng COUNT(*)
            if (e.getErrorCode() == 1062) { // MySQL error code for Duplicate entry for unique key
                request.setAttribute("error", "Lỗi: Tên đăng nhập hoặc Email đã được sử dụng.");
            } else {
                request.setAttribute("error", "Lỗi cơ sở dữ liệu khi đăng ký: " + e.getMessage());
            }
            request.getRequestDispatcher("/dangky.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Đã xảy ra lỗi hệ thống. Vui lòng thử lại sau.");
            request.getRequestDispatcher("/dangky.jsp").forward(request, response);
        } finally {
            // Đảm bảo đóng các tài nguyên cuối cùng
            DBUtils.close(conn, pst, rs);
        }
    }
}