package utils; // Thay đổi package name phù hợp

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
public class DBUtils {
    // === THÔNG TIN KẾT NỐI CƠ SỞ DỮ LIỆU CỦA BẠN ===
    // Đảm bảo thay thế các giá trị placeholder dưới đây bằng thông tin thực tế của bạn.
    private static final String DB_URL = "jdbc:mysql://localhost:3306/ql"; // Ví dụ: jdbc:mysql://localhost:3306/shop_quanao_db
    private static final String USER = "root";    // Ví dụ: root hoặc shop_user
    private static final String PASS = "2204";        // Mật khẩu tương ứng
    public static Connection getConnection() {
        Connection conn = null;
        try {

            Class.forName("com.mysql.cj.jdbc.Driver");

            // Thiết lập kết nối
            conn = DriverManager.getConnection(DB_URL, USER, PASS);
            System.out.println("DEBUG: Kết nối đến MySQL thành công!"); // Log để debug
        } catch (ClassNotFoundException e) {
            System.err.println("Lỗi: Không tìm thấy MySQL JDBC Driver. Vui lòng kiểm tra thư viện 'mysql-connector-j-8.3.0.jar' đã được thêm vào Libraries của project.");
        } catch (SQLException e) {
            System.err.println("Lỗi kết nối cơ sở dữ liệu. Vui lòng kiểm tra URL, Username, Password, và trạng thái MySQL server.");
        }
        return conn;
    }

    public static void closeConnection(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
                System.out.println("DEBUG: Đã đóng kết nối MySQL."); // Log để debug
            } catch (SQLException e) {
                System.err.println("Lỗi khi đóng kết nối: " + e.getMessage());
            }
        }
    }

    public static void main(String[] args) {
        Connection testConn = null;
        try {
            System.out.println("Đang kiểm tra kết nối cơ sở dữ liệu...");
            testConn = getConnection();
            if (testConn != null) {
                System.out.println("Kiểm tra kết nối thành công!");
                // Bạn có thể thử một truy vấn đơn giản ở đây nếu muốn kiểm tra sâu hơn
                // Ví dụ: System.out.println(testConn.createStatement().executeQuery("SELECT 1").next());
            } else {
                System.out.println("Kiểm tra kết nối thất bại!");
            }
        } finally {
            closeConnection(testConn);
        }
    }

    public static void close(Connection conn, PreparedStatement pst, ResultSet rs) {
        // HÃY THAY THẾ DÒNG 'throw new UnsupportedOperationException' BẰNG TOÀN BỘ ĐOẠN CODE NÀY
        try {
            if (rs != null) {
                rs.close();
                System.out.println("DEBUG: Đã đóng ResultSet.");
            }
        } catch (SQLException e) {
            System.err.println("Lỗi khi đóng ResultSet: " + e.getMessage());
        }
        try {
            if (pst != null) {
                pst.close();
                System.out.println("DEBUG: Đã đóng PreparedStatement.");
            }
        } catch (SQLException e) {
            System.err.println("Lỗi khi đóng PreparedStatement: " + e.getMessage());
        }
        try {
            if (conn != null) {
                conn.close();
                System.out.println("DEBUG: Đã đóng Connection.");
            }
        } catch (SQLException e) {
            System.err.println("Lỗi khi đóng Connection: " + e.getMessage());
        }
    }

}