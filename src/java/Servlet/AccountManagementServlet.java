package Servlet;

import dal.UserDAO;
import model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException; // Quan trọng: import SQLException để xử lý lỗi DB
import java.util.List;

// --- Import thư viện băm mật khẩu jBCrypt ---
import org.mindrot.jbcrypt.BCrypt; // Đảm bảo bạn đã thêm jbcrypt JAR vào WEB-INF/lib hoặc trong pom.xml

@WebServlet("/AccountManagementServlet")
public class AccountManagementServlet extends HttpServlet {
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    /**
     * Phương thức kiểm tra quyền admin cho các yêu cầu.
     * Chuyển hướng người dùng không có quyền admin về trang login.
     * @param request HttpServletRequest
     * @param response HttpServletResponse
     * @return true nếu người dùng là admin, false nếu không và đã được chuyển hướng.
     * @throws IOException Nếu có lỗi xảy ra trong quá trình chuyển hướng.
     */
    private boolean isAdmin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false); // Lấy session hiện có, không tạo mới
        // Kiểm tra xem session có tồn tại, thuộc tính "isAdmin" có tồn tại và là true không
        if (session == null || session.getAttribute("isAdmin") == null || !(Boolean) session.getAttribute("isAdmin")) {
            // Nếu không phải admin, chuyển hướng về trang login với thông báo lỗi
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=Bạn không có quyền truy cập trang quản trị.");
            return false;
        }
        return true;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Kiểm tra quyền admin trước khi xử lý bất kỳ yêu cầu GET nào
        if (!isAdmin(request, response)) {
            return; // Dừng xử lý nếu không phải admin
        }

        // Đặt mã hóa ký tự để xử lý tiếng Việt cho các tham số GET và phản hồi
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");
        if (action == null) {
            action = "list"; // Mặc định hiển thị danh sách tài khoản
        }

        switch (action) {
            case "editForm":
                showEditForm(request, response);
                break;
            default: // Bao gồm "list" và các action không xác định khác
                listUsers(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Kiểm tra quyền admin trước khi xử lý bất kỳ yêu cầu POST nào
        if (!isAdmin(request, response)) {
            return; // Dừng xử lý nếu không phải admin
        }

        // Đặt mã hóa ký tự để xử lý tiếng Việt cho các tham số POST và phản hồi
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");
        if (action == null) {
            action = "list"; // Mặc định hiển thị danh sách tài khoản
        }

        switch (action) {
            case "delete":
                deleteUser(request, response);
                break;
            case "update": // Đổi từ "edit" sang "update" để rõ ràng hơn
                updateUser(request, response);
                break;
            case "changePassword":
                changePassword(request, response);
                break;
            case "add":
                addUser(request, response);
                break;
            default:
                listUsers(request, response); // Fallback về hiển thị danh sách
        }
    }

    /**
     * Lấy danh sách người dùng từ DAO và chuyển tiếp đến trang quản lý.
     * Xử lý thông báo thành công/lỗi từ session.
     * @param request HttpServletRequest
     * @param response HttpServletResponse
     * @throws ServletException Nếu có lỗi chuyển tiếp.
     * @throws IOException Nếu có lỗi I/O.
     */
private void listUsers(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
    try {
        // Log 1: Trước khi gọi UserDAO
        System.out.println("AccountManagementServlet.listUsers: Attempting to fetch user list");
        
        List<User> userList = userDAO.getAllUsers();
        
        // Log 2: Kiểm tra userList
        System.out.println("AccountManagementServlet.listUsers: userList size = " + 
                          (userList == null ? "null" : userList.size()));
        
        // Log 3: In chi tiết từng User nếu userList không rỗng
        if (userList != null && !userList.isEmpty()) {
            for (User user : userList) {
                System.out.println("AccountManagementServlet.listUsers: User - ID=" + user.getUserId() + 
                                  ", Username=" + user.getUsername() + 
                                  ", Email=" + user.getEmail() + 
                                  ", FullName=" + user.getFullName() + 
                                  ", Role=" + user.getRole());
            }
        }
        
        request.setAttribute("userList", userList);
        
        // Log 4: Xác nhận trước khi forward
        System.out.println("AccountManagementServlet.listUsers: Forwarding to /admin/manageAccounts.jsp");
        
        request.getRequestDispatcher("/admin/manageAccounts.jsp").forward(request, response);
    } catch (SQLException e) {
        // Log 5: In lỗi SQL
        System.err.println("AccountManagementServlet.listUsers: SQLException - " + e.getMessage());
        e.printStackTrace();
        request.setAttribute("message", "Lỗi cơ sở dữ liệu khi tải danh sách tài khoản: " + e.getMessage());
        request.setAttribute("messageType", "error");
        request.getRequestDispatcher("/admin/manageAccounts.jsp").forward(request, response);
    }
}    /**
     * Xóa một tài khoản người dùng theo userId.
     * Đặt thông báo vào session và chuyển hướng về trang danh sách.
     * @param request HttpServletRequest
     * @param response HttpServletResponse
     * @throws IOException Nếu có lỗi I/O.
     * @throws ServletException Nếu có lỗi Servlet.
     */
    private void deleteUser(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        int userId = 0;
        try {
            userId = Integer.parseInt(request.getParameter("userId"));
            userDAO.deleteUser(userId); // Gọi DAO để xóa người dùng
            // Đặt thông báo thành công vào session
            request.getSession().setAttribute("message", "Xóa tài khoản thành công!");
            request.getSession().setAttribute("messageType", "success");
        } catch (NumberFormatException e) {
            e.printStackTrace();
            request.getSession().setAttribute("message", "ID người dùng không hợp lệ.");
            request.getSession().setAttribute("messageType", "error");
        } catch (SQLException e) {
            e.printStackTrace();
            request.getSession().setAttribute("message", "Lỗi khi xóa tài khoản: " + e.getMessage());
            request.getSession().setAttribute("messageType", "error");
        }
        // Luôn chuyển hướng về trang danh sách sau thao tác POST (Post/Redirect/Get pattern)
        response.sendRedirect(request.getContextPath() + "/AccountManagementServlet?action=list");
    }

    /**
     * Lấy thông tin tài khoản để hiển thị trên form chỉnh sửa.
     * @param request HttpServletRequest
     * @param response HttpServletResponse
     * @throws ServletException Nếu có lỗi chuyển tiếp.
     * @throws IOException Nếu có lỗi I/O.
     */
    private void showEditForm(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int userId = 0;
        try {
            userId = Integer.parseInt(request.getParameter("userId"));
            User user = userDAO.getUserById(userId); // Lấy thông tin người dùng từ DAO

            if (user != null) {
                request.setAttribute("userToEdit", user); // Đặt đối tượng User vào request scope với tên "userToEdit"
                // Chuyển tiếp đến trang form chỉnh sửa tài khoản
                request.getRequestDispatcher("/admin/editAccount.jsp").forward(request, response);
            } else {
                // Nếu không tìm thấy người dùng, đặt thông báo lỗi vào session
                request.getSession().setAttribute("message", "Không tìm thấy tài khoản với ID: " + userId);
                request.getSession().setAttribute("messageType", "error");
                response.sendRedirect(request.getContextPath() + "/AccountManagementServlet?action=list");
            }
        } catch (NumberFormatException e) {
            e.printStackTrace();
            request.getSession().setAttribute("message", "ID người dùng không hợp lệ.");
            request.getSession().setAttribute("messageType", "error");
            response.sendRedirect(request.getContextPath() + "/AccountManagementServlet?action=list");
        } catch (SQLException e) {
            e.printStackTrace();
            request.getSession().setAttribute("message", "Lỗi cơ sở dữ liệu khi tải thông tin tài khoản: " + e.getMessage());
            request.getSession().setAttribute("messageType", "error");
            response.sendRedirect(request.getContextPath() + "/AccountManagementServlet?action=list");
        }
    }

    /**
     * Cập nhật thông tin tài khoản (trừ mật khẩu).
     * @param request HttpServletRequest
     * @param response HttpServletResponse
     * @throws IOException Nếu có lỗi I/O.
     * @throws ServletException Nếu có lỗi Servlet.
     */
    private void updateUser(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        int userId = 0;
        try {
            userId = Integer.parseInt(request.getParameter("userId"));
            String username = request.getParameter("username");
            String email = request.getParameter("email");
            String fullName = request.getParameter("fullName");
            String role = request.getParameter("role");

            // Tạo đối tượng User với thông tin cập nhật
            User updatedUser = new User(userId, username, email, fullName, role);
            
            userDAO.updateUser(updatedUser); // Gọi DAO để cập nhật
            request.getSession().setAttribute("message", "Cập nhật tài khoản thành công!");
            request.getSession().setAttribute("messageType", "success");
            
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("message", "ID người dùng không hợp lệ.");
            request.getSession().setAttribute("messageType", "error");
        } catch (SQLException e) {
            request.getSession().setAttribute("message", "Lỗi khi cập nhật tài khoản: " + e.getMessage());
            request.getSession().setAttribute("messageType", "error");
        }
        response.sendRedirect(request.getContextPath() + "/AccountManagementServlet?action=list");
    }

    /**
     * Thay đổi mật khẩu của người dùng.
     * Mật khẩu mới sẽ được băm trước khi lưu.
     * @param request HttpServletRequest
     * @param response HttpServletResponse
     * @throws IOException Nếu có lỗi I/O.
     * @throws ServletException Nếu có lỗi Servlet.
     */
    private void changePassword(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        int userId = 0;
        try {
            userId = Integer.parseInt(request.getParameter("userId"));
            String newPassword = request.getParameter("newPassword"); // Đây là mật khẩu thô từ form

            // --- Băm mật khẩu mới bằng BCrypt trước khi gửi đến DAO ---
            String hashedPassword = BCrypt.hashpw(newPassword, BCrypt.gensalt()); // Tạo salt mới mỗi lần

            userDAO.changePassword(userId, hashedPassword); // Gọi DAO với mật khẩu đã băm

            request.getSession().setAttribute("message", "Đổi mật khẩu thành công!");
            request.getSession().setAttribute("messageType", "success");
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("message", "ID người dùng hoặc mật khẩu không hợp lệ.");
            request.getSession().setAttribute("messageType", "error");
        } catch (SQLException e) {
            request.getSession().setAttribute("message", "Lỗi khi đổi mật khẩu: " + e.getMessage());
            request.getSession().setAttribute("messageType", "error");
        }
        response.sendRedirect(request.getContextPath() + "/AccountManagementServlet?action=list");
    }

    /**
     * Thêm một tài khoản người dùng mới.
     * Mật khẩu sẽ được băm trước khi lưu.
     * @param request HttpServletRequest
     * @param response HttpServletResponse
     * @throws IOException Nếu có lỗi I/O.
     * @throws ServletException Nếu có lỗi Servlet.
     */
    private void addUser(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String password = request.getParameter("password"); // Đây là mật khẩu thô từ form
        String confirmPassword = request.getParameter("confirmPassword"); // Mật khẩu xác nhận
        String fullName = request.getParameter("fullName");
        String role = request.getParameter("role");

        // Validation phía server
        StringBuilder errorMessage = new StringBuilder();
        
        // Kiểm tra username
        if (username == null || username.trim().isEmpty()) {
            errorMessage.append("Tên đăng nhập không được để trống. ");
        } else if (!username.matches("^[a-zA-Z0-9_]{3,20}$")) {
            errorMessage.append("Tên đăng nhập phải từ 3-20 ký tự, chỉ chứa chữ cái, số và dấu gạch dưới. ");
        }
        
        // Kiểm tra email
        if (email == null || email.trim().isEmpty()) {
            errorMessage.append("Email không được để trống. ");
        } else if (!email.matches("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$")) {
            errorMessage.append("Email không hợp lệ. ");
        }
        
        // Kiểm tra password
        if (password == null || password.trim().isEmpty()) {
            errorMessage.append("Mật khẩu không được để trống. ");
        } else if (password.length() < 8) {
            errorMessage.append("Mật khẩu phải có ít nhất 8 ký tự. ");
        } else if (!password.matches("^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[@$!%*?&])[A-Za-z\\d@$!%*?&]{8,}$")) {
            errorMessage.append("Mật khẩu phải chứa chữ hoa, chữ thường, số và ký tự đặc biệt. ");
        }
        
        // Kiểm tra confirm password
        if (confirmPassword == null || confirmPassword.trim().isEmpty()) {
            errorMessage.append("Vui lòng xác nhận mật khẩu. ");
        } else if (!password.equals(confirmPassword)) {
            errorMessage.append("Mật khẩu xác nhận không khớp. ");
        }
        
        // Kiểm tra role
        if (role == null || role.trim().isEmpty()) {
            errorMessage.append("Vui lòng chọn vai trò. ");
        } else if (!role.equals("user") && !role.equals("admin")) {
            errorMessage.append("Vai trò không hợp lệ. ");
        }
        
        // Nếu có lỗi validation, trả về thông báo lỗi
        if (errorMessage.length() > 0) {
            request.getSession().setAttribute("message", errorMessage.toString());
            request.getSession().setAttribute("messageType", "error");
            response.sendRedirect(request.getContextPath() + "/AccountManagementServlet?action=list");
            return;
        }

        try {
            // --- Băm mật khẩu bằng BCrypt trước khi tạo đối tượng User ---
            String hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt()); // Tạo salt mới mỗi lần

            // Tạo đối tượng User với mật khẩu đã băm
            User user = new User(username.trim(), email.trim(), hashedPassword, 
                               fullName != null ? fullName.trim() : "", role.trim()); // Sử dụng constructor với hashed password
            userDAO.addUser(user); // Gọi DAO để thêm người dùng

            request.getSession().setAttribute("message", "Thêm tài khoản thành công!");
            request.getSession().setAttribute("messageType", "success");
        } catch (SQLException e) {
            // Xử lý lỗi trùng username/email nếu DB có ràng buộc UNIQUE
            if (e.getMessage().contains("duplicate key") || e.getSQLState().equals("23000")) { // Ví dụ cho SQL Server/MySQL unique constraint
                request.getSession().setAttribute("message", "Lỗi: Tên đăng nhập hoặc Email đã tồn tại. Vui lòng chọn giá trị khác.");
            } else {
                request.getSession().setAttribute("message", "Lỗi khi thêm tài khoản: " + e.getMessage());
            }
            request.getSession().setAttribute("messageType", "error");
        }
        response.sendRedirect(request.getContextPath() + "/AccountManagementServlet?action=list");
    }
}