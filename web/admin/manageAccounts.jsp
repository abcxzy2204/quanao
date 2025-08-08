<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="java.util.List" %>
<%@ page import="model.User" %> <%-- Đảm bảo lớp User.java nằm trong package model --%>
<%
    // --- Bắt đầu kiểm tra quyền admin ---
    // Lấy session hiện tại, không tạo mới nếu không tồn tại
    HttpSession currentSession = request.getSession(false);

    // Nếu session không tồn tại HOẶC không có thuộc tính "isAdmin" HOẶC "isAdmin" không phải là true
    if (currentSession == null || currentSession.getAttribute("isAdmin") == null || !(Boolean)currentSession.getAttribute("isAdmin")) {
        // Chuyển hướng người dùng về trang đăng nhập với một thông báo lỗi
        response.sendRedirect(request.getContextPath() + "/login.jsp?error=Bạn không có quyền truy cập trang quản trị.");
        return; // Dừng việc thực thi JSP này
    }
    // --- Kết thúc kiểm tra quyền admin ---

    // Lấy tên người dùng admin đã đăng nhập từ session (nếu có)
    String adminUsername = (String) currentSession.getAttribute("loggedInUser");
    if (adminUsername == null) {
        adminUsername = "Admin"; // Giá trị mặc định nếu không tìm thấy tên người dùng trong session
    }

    // Lấy danh sách tài khoản từ request scope.
    // Danh sách này được AccountManagementServlet đặt vào request trước khi forward đến trang này.
    List<User> userList = (List<User>) request.getAttribute("userList");

    // Lấy thông báo (message) và loại thông báo (messageType: "success" hoặc "error")
    // Các thông báo này được AccountManagementServlet đặt vào session
    String message = (String) currentSession.getAttribute("message");
    String messageType = (String) currentSession.getAttribute("messageType");
    
    // Xóa thông báo khỏi session sau khi lấy để tránh hiển thị lại
    if (message != null) {
        currentSession.removeAttribute("message");
        currentSession.removeAttribute("messageType");
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Tài khoản - Admin</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/admin/admin.css">
    <script src="<%= request.getContextPath() %>/admin/admin.js" defer></script>
    <style>
        /* Responsive CSS cho Admin Navbar & Sidebar */
        @media (max-width: 768px) {
            .navbar {
                flex-direction: row !important;
                align-items: center !important;
                justify-content: space-between !important;
                padding: 0.8rem 1rem !important;
                gap: 1rem !important;
            }
            .logo img {
                height: 45px !important;
            }
            .admin-header-right {
                flex-direction: column !important;
                align-items: flex-end !important;
                gap: 0.5rem !important;
                margin-top: 0 !important;
                width: auto !important;
            }
            .admin-username {
                font-size: 0.9rem !important;
                text-align: right !important;
            }
            .logout-btn {
                padding: 0.4rem 0.8rem !important;
                font-size: 0.8rem !important;
            }
            .admin-wrapper {
                flex-direction: column !important;
                position: relative !important;
            }
            .admin-sidebar {
                width: 100% !important;
                min-height: auto !important;
                padding: 0.5rem 0 !important;
                position: static !important;
                top: auto !important;
                align-self: auto !important;
                background: #34495e !important;
            }
            .admin-sidebar ul {
                display: flex !important;
                flex-wrap: wrap !important;
                justify-content: center !important;
                gap: 0.3rem !important;
                padding: 0 0.5rem !important;
            }
            .admin-sidebar ul li {
                flex: 1 !important;
                min-width: 120px !important;
            }
            .admin-sidebar ul li a {
                padding: 0.6rem 0.8rem !important;
                border-left: none !important;
                border-bottom: 3px solid transparent !important;
                text-align: center !important;
                font-size: 0.85rem !important;
                border-radius: 8px !important;
                margin: 0 0.2rem !important;
            }
            .admin-sidebar ul li a:hover,
            .admin-sidebar ul li a.active {
                border-left-color: transparent !important;
                border-bottom-color: #667eea !important;
                background: rgba(255, 255, 255, 0.1) !important;
            }
            .admin-sidebar ul li a i {
                margin-right: 0 !important;
                display: block !important;
                margin-bottom: 3px !important;
                font-size: 1.1rem !important;
            }
            .admin-content {
                margin: 0.5rem !important;
                padding: 1rem !important;
            }
            .admin-content h1 {
                font-size: 1.5rem !important;
                margin-bottom: 1rem !important;
            }
        }
        @media (max-width: 480px) {
            .navbar {
                padding: 0.6rem 0.8rem !important;
            }
            .logo img {
                height: 40px !important;
            }
            .admin-username {
                font-size: 0.8rem !important;
            }
            .logout-btn {
                padding: 0.3rem 0.6rem !important;
                font-size: 0.75rem !important;
            }
            .admin-sidebar ul {
                gap: 0.2rem !important;
                padding: 0 0.3rem !important;
            }
            .admin-sidebar ul li {
                min-width: 100px !important;
            }
            .admin-sidebar ul li a {
                padding: 0.5rem 0.6rem !important;
                font-size: 0.8rem !important;
            }
            .admin-sidebar ul li a i {
                font-size: 1rem !important;
                margin-bottom: 2px !important;
            }
            .admin-content {
                margin: 0.3rem !important;
                padding: 0.8rem !important;
            }
            .admin-content h1 {
                font-size: 1.3rem !important;
            }
        }
        
        /* Responsive cho bảng danh sách tài khoản */
        @media (max-width: 768px) {
            .table-container {
                padding: 0.5rem !important;
                margin: 0.5rem !important;
            }
            
            .table-container h2 {
                font-size: 1.3rem !important;
                margin-bottom: 1rem !important;
            }
            
            table {
                border-collapse: separate !important;
                border-spacing: 0 15px !important;
                width: 100% !important;
            }
            
            table thead {
                display: none !important;
            }
            
            table tr {
                display: block !important;
                margin-bottom: 15px !important;
                background: #fff !important;
                border: 1px solid #ddd !important;
                border-radius: 10px !important;
                box-shadow: 0 5px 15px rgba(0,0,0,0.05) !important;
                padding: 15px !important;
                transition: transform 0.2s ease !important;
            }
            
            table tr:hover {
                transform: translateY(-3px) !important;
                box-shadow: 0 8px 20px rgba(0,0,0,0.1) !important;
            }
            
            table td {
                display: flex !important;
                justify-content: space-between !important;
                align-items: center !important;
                padding: 8px 0 !important;
                border: none !important;
                border-bottom: 1px dashed #eee !important;
            }
            
            table td:last-child {
                border-bottom: none !important;
                margin-top: 10px !important;
                padding-top: 10px !important;
                flex-direction: column !important;
                align-items: flex-start !important;
                gap: 8px !important;
            }
            
            table td::before {
                content: attr(data-label) !important;
                font-weight: bold !important;
                color: #555 !important;
                min-width: 90px !important;
                text-align: left !important;
                flex-shrink: 0 !important;
            }
            
            .action-buttons {
                width: 100% !important;
                flex-direction: row !important;
                justify-content: flex-start !important;
                gap: 8px !important;
                flex-wrap: wrap !important;
            }
        }
        
        @media (max-width: 480px) {
            .table-container {
                padding: 0.3rem !important;
                margin: 0.3rem !important;
            }
            
            .table-container h2 {
                font-size: 1.2rem !important;
            }
            
            table td {
                flex-direction: column !important;
                align-items: flex-start !important;
            }
            
            table td::before {
                margin-bottom: 3px !important;
            }
        }
    </style>
</head>
<body>
    <header class="navbar">
        <div class="logo">
            <a href="<%= request.getContextPath() %>/admin/adminDashboard.jsp">
                <img src="<%= request.getContextPath() %>/thumb/logo.png" alt="Logo" >
            </a>
        </div>
        <div class="admin-header-right">
            <span class="admin-username"><i class="fas fa-user-shield"></i> Xin chào, Admin <%= adminUsername %>!</span>
            <a href="<%= request.getContextPath() %>/LogoutServlet" class="logout-btn"><i class="fas fa-sign-out-alt"></i> Đăng xuất</a>
        </div>
    </header>

    <div class="admin-wrapper">
        <aside class="admin-sidebar">
            <ul>
                <li><a href="<%= request.getContextPath() %>/AdminDashboardServlet"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/AccountManagementServlet" class="active"><i class="fas fa-users-cog"></i> Quản lý Tài khoản</a></li>
                <li><a href="<%= request.getContextPath() %>/ProductManagementServlet"><i class="fas fa-boxes"></i> Quản lý Sản phẩm</a></li>
                <li><a href="<%= request.getContextPath() %>/OrderManagementServlet"><i class="fas fa-shopping-cart"></i> Quản lý Đơn hàng</a></li>
                <li><a href="<%= request.getContextPath() %>/ReportServlet"><i class="fas fa-chart-line"></i> Báo cáo & Thống kê</a></li>
            </ul>
        </aside>

        <main class="admin-content">
            <h1><i class="fas fa-users-cog"></i> Quản lý Tài khoản</h1>

            <%-- Hiển thị thông báo (thành công/lỗi) nếu có --%>
            <% if (message != null) { %>
                <div class="message <%= messageType %>"><%= message %></div>
            <% } %>

            <div class="add-account-section">
                <h2>Thêm tài khoản mới</h2>
                <form id="addAccountForm" action="<%= request.getContextPath() %>/AccountManagementServlet" method="post" onsubmit="return validateForm()">
                    <input type="hidden" name="action" value="add">
                    <div class="form-group">
                        <label for="newUsername">Tên đăng nhập: <span class="required">*</span></label>
                        <input type="text" id="newUsername" name="username" required 
                               pattern="[a-zA-Z0-9_]{3,20}" 
                               title="Tên đăng nhập phải từ 3-20 ký tự, chỉ chứa chữ cái, số và dấu gạch dưới"
                               onblur="validateUsername()">
                        <span id="usernameError" class="error-message"></span>
                    </div>
                    <div class="form-group">
                        <label for="newEmail">Email: <span class="required">*</span></label>
                        <input type="email" id="newEmail" name="email" required 
                               pattern="[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$"
                               title="Vui lòng nhập email hợp lệ"
                               onblur="validateEmail()">
                        <span id="emailError" class="error-message"></span>
                    </div>
                    <div class="form-group">
                        <label for="newPassword">Mật khẩu: <span class="required">*</span></label>
                        <div class="password-container">
                            <input type="password" id="newPassword" name="password" required 
                                   pattern="^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$"
                                   title="Mật khẩu phải có ít nhất 8 ký tự, bao gồm chữ hoa, chữ thường, số và ký tự đặc biệt"
                                   onblur="validatePassword()">
                            <button type="button" class="toggle-password" onclick="togglePassword()">
                                <i class="fas fa-eye"></i>
                            </button>
                        </div>
                        <span id="passwordError" class="error-message"></span>
                        <div class="password-strength" id="passwordStrength"></div>
                    </div>
                    <div class="form-group">
                        <label for="confirmPassword">Xác nhận mật khẩu: <span class="required">*</span></label>
                        <div class="password-container">
                            <input type="password" id="confirmPassword" name="confirmPassword" required
                                   onblur="validateConfirmPassword()">
                            <button type="button" class="toggle-password" onclick="toggleConfirmPassword()">
                                <i class="fas fa-eye"></i>
                            </button>
                        </div>
                        <span id="confirmPasswordError" class="error-message"></span>
                    </div>
                    <div class="form-group">
                        <label for="newFullName">Họ và tên:</label>
                        <input type="text" id="newFullName" name="fullName" 
                               pattern="[a-zA-ZÀ-ỹ\s]{2,50}"
                               title="Họ và tên phải từ 2-50 ký tự, chỉ chứa chữ cái và khoảng trắng">
                    </div>
                    <div class="form-group">
                        <label for="newRole">Vai trò: <span class="required">*</span></label>
                        <select id="newRole" name="role" required>
                            <option value="">-- Chọn vai trò --</option>
                            <option value="user">User</option>
                            <option value="admin">Admin</option>
                        </select>
                    </div>
                    <div class="form-group full-width">
                        <button type="submit" id="submitBtn" class="submit-btn">
                            <i class="fas fa-plus-circle"></i> Thêm Tài khoản
                        </button>
                        <button type="reset" class="reset-btn">
                            <i class="fas fa-undo"></i> Làm mới
                        </button>
                    </div>
                </form>
            </div>

        <div class="table-container">
    <h2>Danh sách Tài khoản</h2>
    <table>
        <thead>
            <tr>
                <th>ID</th>
                <th>Tên đăng nhập</th>
                <th>Email</th>
                <th>Họ và tên</th>
                <th>Vai trò</th>
                <th>Thao tác</th>
            </tr>
        </thead>
        <tbody>
<% 
    // Log 1: Kiểm tra trạng thái userList
    System.out.println("JSP manageAccounts: userList = " + (userList == null ? "null" : userList.size()));
    
    if (userList != null && !userList.isEmpty()) {
        for (User user : userList) {
            // Log 2: In chi tiết từng User
            System.out.println("JSP manageAccounts: Rendering user - ID=" + user.getUserId() + 
                              ", Username=" + user.getUsername() + 
                              ", Email=" + user.getEmail() + 
                              ", FullName=" + (user.getFullName() != null ? user.getFullName() : "N/A") + 
                              ", Role=" + user.getRole());
%>
            <tr>
                <td data-label="ID"><%= user.getUserId() %></td>
                <td data-label="Tên đăng nhập"><%= user.getUsername() %></td>
                <td data-label="Email"><%= user.getEmail() %></td>
                <td data-label="Họ và tên"><%= user.getFullName() != null ? user.getFullName() : "N/A" %></td>
                <td data-label="Vai trò"><%= user.getRole() %></td>
                <td data-label="Thao tác" class="action-buttons">
                    <a href="<%= request.getContextPath() %>/AccountManagementServlet?action=editForm&userId=<%= user.getUserId() %>" class="edit-btn"><i class="fas fa-edit"></i> Sửa</a>
                    <form action="<%= request.getContextPath() %>/AccountManagementServlet" method="post" style="display:inline;" onsubmit="return confirm('Bạn có chắc chắn muốn xóa tài khoản <%= user.getUsername() %> này không?');">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="userId" value="<%= user.getUserId() %>">
                        <button type="submit" class="delete-btn"><i class="fas fa-trash-alt"></i> Xóa</button>
                    </form>
                </td>
            </tr>
<%      } 
    } else { %>
        <tr><td colspan="6">Không có tài khoản nào để hiển thị.</td></tr>
<% } %>
        </tbody>
    </table>
</div>
        </main>
    </div>
    <%-- Stylesheets được nhúng trực tiếp vào đây để tiện cho việc kiểm tra --%>
    <style>
        /* admin.css */

/* Reset & Base Styles */
* {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: 'Arial', sans-serif;
    line-height: 1.6;
    color: #333;
    background: #f4f7f6; /* Lighter background for admin panel */
    min-height: 100vh;
    display: flex;
    flex-direction: column;
}

/* Navbar (Header) Styles */
.navbar {
    background: rgba(255, 255, 255, 0.95);
    backdrop-filter: blur(10px);
    padding: 1rem 2rem;
    box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
    position: sticky;
    top: 0;
    z-index: 1000;
    border-bottom: 2px solid #667eea;
    display: flex;
    justify-content: space-between;
    align-items: center;
}

.logo img {
    height: 60px;
    filter: drop-shadow(0 2px 4px rgba(0,0,0,0.2));
}

.admin-header-right {
    display: flex;
    align-items: center;
    gap: 1rem;
}

.admin-username {
    font-weight: bold;
    color: #333;
    font-size: 1.1rem;
}

.logout-btn {
    background: linear-gradient(45deg, #ff4757, #cc2a36);
    color: white;
    padding: 0.6rem 1.2rem;
    border-radius: 25px;
    text-decoration: none;
    font-weight: 500;
    transition: all 0.3s ease;
}

.logout-btn:hover {
    opacity: 0.9;
    transform: translateY(-2px);
    box-shadow: 0 5px 15px rgba(255, 71, 87, 0.4);
}

/* Admin Layout (Wrapper, Sidebar, Content) */
.admin-wrapper {
    display: flex;
    flex: 1;
    padding-top: 0;
}

.admin-sidebar {
            width: 250px;
            background: #2c3e50; /* Dark sidebar */
            color: white;
            padding: 2rem 0;
            box-shadow: 2px 0 10px rgba(0,0,0,0.1);
            min-height: calc(100vh - 80px); /* Adjust based on navbar height */
            position: sticky;
            top: 80px; /* Stick right below the navbar */
            align-self: flex-start; /* Important for sticky in flex containers */
        }

        .admin-sidebar ul {
            list-style: none;
            padding: 0;
            margin: 0;
        }

        .admin-sidebar ul li a {
            display: block;
            padding: 1rem 1.5rem;
            color: #ecf0f1;
            text-decoration: none;
            border-left: 5px solid transparent;
            transition: all 0.3s ease;
        }

        .admin-sidebar ul li a i {
            margin-right: 10px;
            font-size: 1.1rem;
        }

        .admin-sidebar ul li a:hover,
        .admin-sidebar ul li a.active {
            background: #34495e;
            border-left-color: #667eea;
            color: white;
        }

.admin-content {
    flex: 1;
    padding: 2rem;
    background: #ffffff;
    border-radius: 10px;
    margin: 2rem;
    box-shadow: 0 5px 20px rgba(0,0,0,0.05);
}

.admin-content h1 {
    color: #333;
    margin-bottom: 1.5rem;
    font-size: 2.2rem;
    border-bottom: 2px solid #eee;
    padding-bottom: 1rem;
}

/* Stat Cards for Dashboard */
.admin-stats {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
    gap: 1.5rem;
    margin-bottom: 2rem;
}

.stat-card {
    background: linear-gradient(45deg, #667eea, #764ba2);
    color: white;
    padding: 1.5rem;
    border-radius: 15px;
    box-shadow: 0 5px 15px rgba(0,0,0,0.1);
    text-align: center;
    transition: transform 0.3s ease;
}

.stat-card:hover {
    transform: translateY(-5px);
}

.stat-card .icon {
    font-size: 2.5rem;
    margin-bottom: 0.8rem;
}

.stat-card .value {
    font-size: 2rem;
    font-weight: bold;
}

.stat-card .label {
    font-size: 0.9rem;
    opacity: 0.8;
    margin-top: 0.5rem;
}

/* Recent Activities Section */
.recent-activities {
    background: #fff;
    padding: 1.5rem;
    border-radius: 10px;
    box-shadow: 0 5px 15px rgba(0,0,0,0.05);
}
.recent-activities h2 {
    font-size: 1.8rem;
    color: #333;
    margin-bottom: 1rem;
    border-bottom: 1px solid #eee;
    padding-bottom: 0.8rem;
}
.recent-activities ul {
    list-style: none;
    padding: 0;
}
.recent-activities ul li {
    padding: 0.8rem 0;
    border-bottom: 1px dashed #f0f0f0;
    color: #555;
    display: flex;
    align-items: center;
    gap: 0.8rem;
}
.recent-activities ul li:last-child {
    border-bottom: none;
}
.recent-activities ul li i {
    color: #667eea;
    font-size: 1.1rem;
}

/* Form & Table Styles (common for manageAccounts, manageProducts, reports) */
.add-account-section, .add-product-section, .report-section {
    margin-bottom: 2rem;
    background: #fff;
    padding: 1.5rem;
    border-radius: 10px;
    box-shadow: 0 5px 15px rgba(0,0,0,0.05);
}
.add-account-section h2, .add-product-section h2, .report-section h2 {
    margin-bottom: 1rem;
    color: #333;
    border-bottom: 1px solid #eee; /* Add for consistency */
    padding-bottom: 0.5rem; /* Add for consistency */
}
.add-account-section form, .add-product-section form {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 1rem;
}
.add-account-section .form-group label, .add-product-section .form-group label {
    display: block;
    margin-bottom: 0.5rem;
    font-weight: bold;
}
.add-account-section .form-group input,
.add-account-section .form-group select,
.add-product-section .form-group input,
.add-product-section .form-group textarea,
.add-product-section .form-group select {
    width: 100%;
    padding: 0.7rem;
    border: 1px solid #ddd;
    border-radius: 5px;
    font-size: 1em;
}
.add-account-section .full-width, .add-product-section .full-width {
    grid-column: 1 / -1;
}
.add-account-section button, .add-product-section button {
    background: linear-gradient(45deg, #667eea, #764ba2);
    color: white;
    padding: 0.8rem 1.5rem;
    border: none;
    border-radius: 8px;
    cursor: pointer;
    font-size: 1em;
    font-weight: bold;
    transition: transform 0.3s ease, box-shadow 0.3s ease;
}
.add-account-section button:hover, .add-product-section button:hover {
    transform: translateY(-2px);
    box-shadow: 0 5px 15px rgba(0,0,0,0.1);
}

.table-container {
    margin-top: 2rem;
    background: #fff;
    padding: 1.5rem;
    border-radius: 10px;
    box-shadow: 0 5px 15px rgba(0,0,0,0.05);
    overflow-x: auto;
}
table {
    width: 100%;
    border-collapse: collapse;
    margin-top: 1rem;
}
table th, table td {
    padding: 12px 15px;
    border: 1px solid #ddd;
    text-align: left;
    vertical-align: middle;
}
table th {
    background-color: #667eea;
    color: white;
    font-weight: bold;
    text-transform: uppercase;
    font-size: 0.9em;
}
table tr:nth-child(even) {
    background-color: #f8f8f8;
}
table tr:hover {
    background-color: #f1f1f1;
}
.action-buttons {
    display: flex;
    gap: 5px;
    justify-content: center;
}
.action-buttons button, .action-buttons a {
    padding: 8px 12px;
    border: none;
    border-radius: 5px;
    cursor: pointer;
    font-size: 0.9em;
    text-decoration: none;
    color: white;
    transition: opacity 0.3s ease;
}
.action-buttons .edit-btn {
    background-color: #28a745;
}
.action-buttons .delete-btn {
    background-color: #dc3545;
}
.action-buttons button:hover, .action-buttons a:hover {
    opacity: 0.8;
}

/* Message Styles */
.message {
    padding: 1rem;
    border-radius: 10px;
    margin-bottom: 1rem;
    text-align: center;
    display: block;
}
.message.error {
    background: rgba(255, 71, 87, 0.1);
    border: 1px solid #ff4757;
    color: #ff4757;
}
.message.success {
    background: rgba(46, 204, 113, 0.1);
    border: 1px solid #2ecc71;
    color: #2ecc71;
}

/* Report Specific Styles */
.report-filter {
    margin-bottom: 1.5rem;
    display: flex;
    align-items: center;
    gap: 1rem;
}
.report-filter label {
    font-weight: bold;
}
.report-filter select, .report-filter button {
    padding: 0.6rem 1rem;
    border-radius: 5px;
    border: 1px solid #ccc;
    font-size: 1em;
}
.report-filter button {
    background: linear-gradient(45deg, #667eea, #764ba2);
    color: white;
    cursor: pointer;
    transition: opacity 0.3s ease;
}
.report-filter button:hover {
    opacity: 0.9;
}
.report-section .chart-container {
    width: 100%;
    max-width: 800px;
    margin: 20px auto;
}


/* Responsive Design for Admin Panel */
@media (max-width: 768px) {
    .navbar {
        flex-direction: column;
        align-items: flex-start;
        padding: 1rem;
    }
    .admin-header-right {
        margin-top: 1rem;
        width: 100%;
        justify-content: center;
    }
    .admin-wrapper {
        flex-direction: column;
    }
   
    .admin-content {
        margin: 1rem;
        padding: 1.5rem;
    }
    .admin-stats {
        grid-template-columns: 1fr;
    }
    .add-account-section form, .add-product-section form {
        grid-template-columns: 1fr; /* Stack columns on small screens */
    }
    .report-filter {
        flex-direction: column;
        align-items: flex-start;
    }
}
</style>
</body>
</html>