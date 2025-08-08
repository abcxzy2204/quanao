package dal;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException; // Import SQLException cụ thể
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import model.User; // Đảm bảo import đúng model.User

/**
 * Lớp UserDAO để tương tác với bảng User trong cơ sở dữ liệu.
 */
public class UserDAO {

    /**
     * Lấy tất cả người dùng từ cơ sở dữ liệu.
     * @return Danh sách các đối tượng User (không bao gồm mật khẩu thô).
     * @throws SQLException Nếu có lỗi xảy ra trong quá trình truy vấn cơ sở dữ liệu.
     */
public List<User> getAllUsers() throws SQLException {
    List<User> list = new ArrayList<>();
    String sql;
    sql = "SELECT user_id, username, email, full_name, role FROM users";
    try (Connection conn = DBContext.getConnection()) {
        // Log 1: Xác nhận kết nối database
        System.out.println("UserDAO.getAllUsers: Database connection established successfully");
        
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            // Log 2: Xác nhận truy vấn SQL
           System.out.println("UserDAO.getAllUsers: Database connection established successfully");
System.out.println("UserDAO.getAllUsers: Executing query: " + sql);

            
            while (rs.next()) {
                User u = new User(
                    rs.getInt("user_id"),
                    rs.getString("username"),
                    rs.getString("email"),
                    rs.getString("full_name"),
                    rs.getString("role")
                );
                list.add(u);
                // Log 3: In thông tin chi tiết của mỗi User
                System.out.println("UserDAO.getAllUsers: Found user - ID=" + u.getUserId() + 
                                  ", Username=" + u.getUsername() + 
                                  ", Email=" + u.getEmail() + 
                                  ", FullName=" + u.getFullName() + 
                                  ", Role=" + u.getRole());
            }
            // Log 4: In số lượng người dùng trả về
            System.out.println("UserDAO.getAllUsers: Retrieved " + list.size() + " users");
        }
    } catch (SQLException e) {
        // Log 5: In chi tiết lỗi SQL
        System.err.println("UserDAO.getAllUsers: SQLException - SQLState: " + e.getSQLState() + 
                          ", Error Code: " + e.getErrorCode() + 
                          ", Message: " + e.getMessage());
        printSQLException(e);
        throw e;
    } catch (Exception e) {
        // Log 6: In lỗi khác (ví dụ: lỗi kết nối)
        System.err.println("UserDAO.getAllUsers: Unexpected error - " + e.getMessage());
        throw new SQLException("Error getting DB connection for getAllUsers", e);
    }
    return list;
}public User getUserById(int userId) throws SQLException {
    String sql = "SELECT user_id, username, email, password, full_name, role FROM users WHERE user_id = ?";
    User user = null;
    try (Connection conn = DBContext.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql)) {
        ps.setInt(1, userId);
        try (ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                User u = new User(
                    rs.getInt("user_id"),
                    rs.getString("username"),
                    rs.getString("email"),
                    rs.getString("full_name"),
                    rs.getString("role")
                );
                user = u; // Gán giá trị cho biến user
                
            }
        }
    } catch (SQLException e) {
        printSQLException(e);
        throw e;
    } catch (Exception e) {
        throw new SQLException("Error getting DB connection for getUserById", e);
    }
    return user;
}
    /**
     * Thêm một người dùng mới vào cơ sở dữ liệu.
     * Mật khẩu trong đối tượng User phải là mật khẩu đã được băm.
     * @param user Đối tượng User cần thêm (bao gồm mật khẩu đã băm).
     * @throws SQLException Nếu có lỗi xảy ra trong quá trình thêm vào cơ sở dữ liệu.
     */
public void addUser(User user) throws SQLException {
    // Nếu bảng users có cột created_at, sử dụng câu lệnh này:
    // String sql = "INSERT INTO users (username, email, password, full_name, role, created_at) VALUES (?, ?, ?, ?, ?, NOW())";
    
    // Nếu bảng users không có cột created_at, sử dụng câu lệnh này:
    String sql = "INSERT INTO users (username, email, password, full_name, role) VALUES (?, ?, ?, ?, ?)";
    
    try (Connection conn = DBContext.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql)) {
        ps.setString(1, user.getUsername());
        ps.setString(2, user.getEmail());
        ps.setString(3, user.getPassword());
        ps.setString(4, user.getFullName());
        ps.setString(5, user.getRole());
        ps.executeUpdate();
    } catch (SQLException e) {
        printSQLException(e);
        throw e;
    } catch (Exception e) {
        e.printStackTrace();
        throw new SQLException("Error getting DB connection for addUser", e);
    }
}
    /**
     * Cập nhật thông tin người dùng trong cơ sở dữ liệu (không bao gồm mật khẩu).
     * @param user Đối tượng User với thông tin đã cập nhật.
     * @throws SQLException Nếu có lỗi xảy ra trong quá trình cập nhật cơ sở dữ liệu.
     */
    public void updateUser(User user) throws SQLException {
        String sql = "UPDATE users SET username=?, email=?, full_name=?, role=? WHERE user_id=?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, user.getUsername());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getFullName());
            ps.setString(4, user.getRole());
            ps.setInt(5, user.getUserId());
            ps.executeUpdate();
        } catch (SQLException e) {
            printSQLException(e);
            throw e;
        } catch (Exception e) {
            e.printStackTrace();
            throw new SQLException("Error getting DB connection for updateUser", e);
        }
    }

    /**
     * Xóa người dùng khỏi cơ sở dữ liệu.
     * @param userId ID của người dùng cần xóa.
     * @throws SQLException Nếu có lỗi xảy ra trong quá trình xóa khỏi cơ sở dữ liệu.
     */
    public void deleteUser(int userId) throws SQLException {
        String sql = "DELETE FROM users WHERE user_id=?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        } catch (SQLException e) {
            printSQLException(e);
            throw e;
        } catch (Exception e) {
            e.printStackTrace();
            throw new SQLException("Error getting DB connection for deleteUser", e);
        }
    }

    /**
     * Thay đổi mật khẩu của người dùng.
     * Mật khẩu mới phải là mật khẩu đã được băm.
     * @param userId ID của người dùng.
     * @param newHashedPassword Mật khẩu mới đã được băm.
     * @throws SQLException Nếu có lỗi xảy ra trong quá trình cập nhật mật khẩu.
     */
    public void changePassword(int userId, String newHashedPassword) throws SQLException {
        String sql = "UPDATE users SET password=? WHERE user_id=?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, newHashedPassword);
            ps.setInt(2, userId);
            ps.executeUpdate();
        } catch (SQLException e) {
            printSQLException(e);
            throw e;
        } catch (Exception e) {
            e.printStackTrace();
            throw new SQLException("Error getting DB connection for changePassword", e);
        }
    }

    /**
     * Phương thức trợ giúp để in thông tin chi tiết về SQLException.
     * @param ex Ngoại lệ SQLException cần in.
     */
    private void printSQLException(SQLException ex) {
        for (Throwable e : ex) {
            if (e instanceof SQLException) {
                e.printStackTrace(System.err);
                System.err.println("SQLState: " + ((SQLException) e).getSQLState());
                System.err.println("Error Code: " + ((SQLException) e).getErrorCode());
                System.err.println("Message: " + e.getMessage());
                Throwable t = ex.getCause();
                while (t != null) {
                    System.out.println("Cause: " + t);
                    t = t.getCause();
                }
            }
        }
    }   
}