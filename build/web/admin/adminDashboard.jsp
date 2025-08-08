<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="java.util.*" %>
<%@ page import="model.*" %>
<%
    HttpSession currentSession = request.getSession(false);
    // Kiểm tra xem session có tồn tại, có thuộc tính "isAdmin" và thuộc tính đó có giá trị là true không.
    if (currentSession == null || currentSession.getAttribute("isAdmin") == null || !(Boolean)currentSession.getAttribute("isAdmin")) {
        response.sendRedirect(request.getContextPath() + "/taikhoan.jsp?error=Bạn không có quyền truy cập trang quản trị.");
        return;
    }
    String adminUsername = (String) currentSession.getAttribute("loggedInUser"); // Lấy từ loggedInUser
    if (adminUsername == null) {
        adminUsername = "Admin";
    }
    
    // Lấy dữ liệu từ servlet
    Map<String, Object> dashboardData = (Map<String, Object>) request.getAttribute("dashboardData");
    
    // Nếu không có dữ liệu từ servlet, sử dụng dữ liệu mặc định
    int totalUsers = dashboardData != null ? (Integer) dashboardData.get("totalUsers") : 500;
    int totalProducts = dashboardData != null ? (Integer) dashboardData.get("totalProducts") : 1200;
    int totalOrders = dashboardData != null ? (Integer) dashboardData.get("totalOrders") : 75;
    double monthlyRevenue = dashboardData != null ? (Double) dashboardData.get("monthlyRevenue") : 25000.0;
    double totalRevenue = dashboardData != null ? (Double) dashboardData.get("totalRevenue") : 150000.0;
    
    List<Order> recentOrders = dashboardData != null ? (List<Order>) dashboardData.get("recentOrders") : new ArrayList<>();
    List<User> recentUsers = dashboardData != null ? (List<User>) dashboardData.get("recentUsers") : new ArrayList<>();
    List<Product> recentProducts = dashboardData != null ? (List<Product>) dashboardData.get("recentProducts") : new ArrayList<>();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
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

 /* Activity Sections for Dashboard */
 .activity-section {
     margin-bottom: 2rem;
 }

 .activity-section h3 {
     color: #333;
     margin-bottom: 1rem;
     font-size: 1.2rem;
     font-weight: 600;
     display: flex;
     align-items: center;
     gap: 0.5rem;
     border-bottom: 1px solid #eee;
     padding-bottom: 0.5rem;
 }

 .activity-section h3 i {
     color: #667eea;
 }

 .activity-section ul {
     list-style: none;
     padding: 0;
 }

 .activity-section ul li {
     padding: 0.8rem 0;
     border-bottom: 1px dashed #f0f0f0;
     color: #555;
     display: flex;
     align-items: center;
     gap: 0.8rem;
 }

 .activity-section ul li:last-child {
     border-bottom: none;
 }

 .activity-section ul li i {
     color: #667eea;
     font-size: 1.1rem;
 }

 .activity-section ul li span {
     flex: 1;
 }

 .activity-section ul li .activity-time {
     color: #6c757d;
     font-size: 0.9rem;
     font-weight: 500;
 }

 .activity-section ul li.no-activity {
     color: #6c757d;
     font-style: italic;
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

        /* Responsive CSS cho Admin Dashboard */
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
            
            .admin-stats {
                grid-template-columns: 1fr !important;
                gap: 1rem !important;
            }
            
            .stat-card {
                padding: 1rem !important;
            }
            
            .stat-card .value {
                font-size: 1.5rem !important;
            }
            
            .stat-card .label {
                font-size: 0.8rem !important;
            }
            
            .activity-time {
                display: none !important;
            }
            
            .recent-activities {
                margin-top: 1rem !important;
            }
            
            .recent-activities h2 {
                font-size: 1.3rem !important;
            }
            
            .activity-section h3 {
                font-size: 1.1rem !important;
            }
        }
        
        /* Extra small screens */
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
            
            .stat-card {
                padding: 0.8rem !important;
            }
            
            .stat-card .value {
                font-size: 1.3rem !important;
            }
            
            .stat-card .label {
                font-size: 0.75rem !important;
            }
            
            .recent-activities h2 {
                font-size: 1.2rem !important;
            }
            
            .activity-section h3 {
                font-size: 1rem !important;
            }
        }
    </style>
</head>
<body>
    <header class="navbar">
        <div class="logo">
            <a href="<%= request.getContextPath() %>/AdminDashboardServlet">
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
                <li><a href="<%= request.getContextPath() %>/AdminDashboardServlet" class="active"><i class="fas fa-tachometer-alt"></i> Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/AccountManagementServlet"><i class="fas fa-users-cog"></i> Quản lý Tài khoản</a></li>
                <li><a href="<%= request.getContextPath() %>/ProductManagementServlet"><i class="fas fa-boxes"></i> Quản lý Sản phẩm</a></li>
                <li><a href="<%= request.getContextPath() %>/OrderManagementServlet"><i class="fas fa-shopping-cart"></i> Quản Lý Đơn Hàng</a></li>
                <li><a href="<%= request.getContextPath() %>/ReportServlet"><i class="fas fa-chart-line"></i> Báo cáo & Thống kê</a></li>
            </ul>
        </aside>

        <main class="admin-content">
            <h1><i class="fas fa-chart-pie"></i> Tổng quan Dashboard</h1>

            <div class="admin-stats">
                <div class="stat-card">
                    <div class="icon"><i class="fas fa-user-friends"></i></div>
                    <div class="value"><%= totalUsers %></div>
                    <div class="label">Tổng Tài khoản</div>
                </div>
                <div class="stat-card">
                    <div class="icon"><i class="fas fa-box-open"></i></div>
                    <div class="value"><%= totalProducts %></div>
                    <div class="label">Tổng Sản phẩm</div>
                </div>
                <div class="stat-card">
                    <div class="icon"><i class="fas fa-dollar-sign"></i></div>
                    <div class="value"><%= String.format("%,.0f", monthlyRevenue) %></div>
                    <div class="label">Doanh thu Tháng này</div>
                </div>
                <div class="stat-card">
                    <div class="icon"><i class="fas fa-chart-line"></i></div>
                    <div class="value"><%= String.format("%,.0f", totalRevenue) %></div>
                    <div class="label">Tổng Doanh thu</div>
                </div>
                <div class="stat-card">
                    <div class="icon"><i class="fas fa-shopping-bag"></i></div>
                    <div class="value"><%= totalOrders %></div>
                    <div class="label">Đơn hàng mới</div>
                </div>
            </div>

            <section class="recent-activities">
                <h2><i class="fas fa-clock"></i> Hoạt động gần đây</h2>
                
                <!-- Sản phẩm mới cập nhật -->
                <div class="activity-section">
                    <h3><i class="fas fa-box"></i> Sản phẩm mới cập nhật</h3>
                    <ul>
                        <% if (recentProducts != null && !recentProducts.isEmpty()) { %>
                            <% for (Product product : recentProducts) { %>
                                <li>
                                    <i class="fas fa-edit"></i>
                                    <span>Sản phẩm "<strong><%= product.getTenSanPham() %></strong>" đã được cập nhật</span>
                                    <span class="activity-time">Mới nhất</span>
                                </li>
                            <% } %>
                        <% } else { %>
                            <li class="no-activity">Chưa có sản phẩm nào được cập nhật gần đây</li>
                        <% } %>
                    </ul>
                </div>

                <!-- Người dùng mới đăng ký -->
                <div class="activity-section">
                    <h3><i class="fas fa-user-plus"></i> Người dùng mới đăng ký</h3>
                    <ul>
                        <% if (recentUsers != null && !recentUsers.isEmpty()) { %>
                            <% for (User user : recentUsers) { %>
                                <li>
                                    <i class="fas fa-user-plus"></i>
                                    <span>Người dùng "<strong><%= user.getFullName() != null ? user.getFullName() : user.getUsername() %></strong>" đã đăng ký tài khoản</span>
                                    <span class="activity-time">Mới nhất</span>
                                </li>
                            <% } %>
                        <% } else { %>
                            <li class="no-activity">Chưa có người dùng mới đăng ký gần đây</li>
                        <% } %>
                    </ul>
                </div>

                <!-- Đơn hàng mới -->
                <div class="activity-section">
                    <h3><i class="fas fa-shopping-cart"></i> Đơn hàng mới</h3>
                    <ul>
                        <% if (recentOrders != null && !recentOrders.isEmpty()) { %>
                            <% for (Order order : recentOrders) { %>
                                <li>
                                    <i class="fas fa-shopping-cart"></i>
                                    <span>Đơn hàng #<strong><%= order.getId() %></strong> - <%= order.getCustomerName() != null ? order.getCustomerName() : "Khách hàng" %> - <%= String.format("%,.0f", order.getTotalAmount()) %> VNĐ</span>
                                    <span class="activity-time">
                                        <% if (order.getOrderDate() != null) { %>
                                            <%= new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(order.getOrderDate()) %>
                                        <% } else { %>
                                            Mới nhất
                                        <% } %>
                                    </span>
                                </li>
                            <% } %>
                        <% } else { %>
                            <li class="no-activity">Chưa có đơn hàng mới gần đây</li>
                        <% } %>
                    </ul>
                </div>
            </section>
        </main>
    </div>

    <script src="<%= request.getContextPath() %>/admin/admin.js"></script>
</body>
</html>