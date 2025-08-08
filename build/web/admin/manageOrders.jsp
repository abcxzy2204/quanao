<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Order" %>
<%@ page import="dal.OrderDAO" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%
    // Kiểm tra quyền admin
    HttpSession currentSession = request.getSession(false);
    if (currentSession == null || currentSession.getAttribute("isAdmin") == null || !(Boolean)currentSession.getAttribute("isAdmin")) {
        response.sendRedirect(request.getContextPath() + "/login.jsp?error=Bạn không có quyền truy cập trang quản trị.");
        return;
    }

    String adminUsername = (String) currentSession.getAttribute("loggedInUser");
    if (adminUsername == null) {
        adminUsername = "Admin";
    }

    // Lấy dữ liệu từ request
    List<Order> orders = (List<Order>) request.getAttribute("orders");
    OrderDAO.OrderStatistics stats = (OrderDAO.OrderStatistics) request.getAttribute("stats");
    String selectedStatus = (String) request.getAttribute("selectedStatus");
    
    // Lấy thông báo từ session
    String message = (String) currentSession.getAttribute("message");
    String messageType = (String) currentSession.getAttribute("messageType");
    
    if (message != null) {
        currentSession.removeAttribute("message");
        currentSession.removeAttribute("messageType");
    }
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy HH:mm");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Đơn hàng - Admin</title>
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
    </style>
</head>
<body>
    <header class="navbar">
        <div class="logo">
            <a href="<%= request.getContextPath() %>/admin/adminDashboard.jsp">
                <img src="<%= request.getContextPath() %>/thumb/logo.png" alt="Logo">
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
                <li><a href="<%= request.getContextPath() %>/AccountManagementServlet"><i class="fas fa-users-cog"></i> Quản lý Tài khoản</a></li>
                <li><a href="<%= request.getContextPath() %>/ProductManagementServlet"><i class="fas fa-boxes"></i> Quản lý Sản phẩm</a></li>
                <li><a href="<%= request.getContextPath() %>/OrderManagementServlet" class="active"><i class="fas fa-shipping-fast"></i> Quản lý Đơn hàng</a></li>
                <li><a href="<%= request.getContextPath() %>/ReportServlet"><i class="fas fa-chart-line"></i> Báo cáo & Thống kê</a></li>
            </ul>
        </aside>

        <main class="admin-content">
            <h1><i class="fas fa-shipping-fast"></i> Quản lý Đơn hàng</h1>

            <%-- Hiển thị thông báo --%>
            <% if (message != null) { %>
                <div class="message <%= messageType %>"><%= message %></div>
            <% } %>

            <%-- Thống kê đơn hàng --%>
            <% if (stats != null) { %>
            <div class="order-stats">
                <div class="stat-card">
                    <div class="icon"><i class="fas fa-shopping-cart"></i></div>
                    <div class="value"><%= stats.getTotalOrders() %></div>
                    <div class="label">Tổng đơn hàng</div>
                </div>
                <div class="stat-card">
                    <div class="icon"><i class="fas fa-clock"></i></div>
                    <div class="value"><%= stats.getStatusCounts().getOrDefault("Pending", 0) %></div>
                    <div class="label">Chờ xử lý</div>
                </div>
                <div class="stat-card">
                    <div class="icon"><i class="fas fa-truck"></i></div>
                    <div class="value"><%= stats.getStatusCounts().getOrDefault("Shipped", 0) %></div>
                    <div class="label">Đang giao</div>
                </div>
                <div class="stat-card">
                    <div class="icon"><i class="fas fa-check-circle"></i></div>
                    <div class="value"><%= stats.getStatusCounts().getOrDefault("Delivered", 0) %></div>
                    <div class="label">Đã giao</div>
                </div>
                <div class="stat-card">
                    <div class="icon"><i class="fas fa-dollar-sign"></i></div>
                    <div class="value"><%= String.format("%,.0f", stats.getTotalRevenue()) %>đ</div>
                    <div class="label">Doanh thu</div>
                </div>
            </div>
            <% } %>

            <%-- Bộ lọc đơn hàng --%>
            <div class="order-filter">
                <form action="<%= request.getContextPath() %>/OrderManagementServlet" method="post">
                    <input type="hidden" name="action" value="filter">
                    <div class="filter-group">
                        <label for="status">Trạng thái:</label>
                        <select id="status" name="status">
                            <option value="all" <%= "all".equals(selectedStatus) ? "selected" : "" %>>Tất cả</option>
                            <option value="Pending" <%= "Pending".equals(selectedStatus) ? "selected" : "" %>>Chờ xử lý</option>
                            <option value="Processing" <%= "Processing".equals(selectedStatus) ? "selected" : "" %>>Đang xử lý</option>
                            <option value="Shipped" <%= "Shipped".equals(selectedStatus) ? "selected" : "" %>>Đang Giao</option>
                            <option value="Delivered" <%= "Delivered".equals(selectedStatus) ? "selected" : "" %>>Đã nhận hàng</option>
                            <option value="Cancelled" <%= "Cancelled".equals(selectedStatus) ? "selected" : "" %>>Đã hủy</option>
                        </select>
                        <button type="submit" class="filter-btn">
                            <i class="fas fa-filter"></i> Lọc
                        </button>
                    </div>
                </form>
            </div>

            <%-- Danh sách đơn hàng --%>
            <div class="table-container">
                <h2>Danh sách Đơn hàng</h2>
                <table>
                    <thead>
                        <tr>
                            <th>Mã ĐH</th>
                            <th>Khách hàng</th>
                            <th>Ngày đặt</th>
                            <th>Tổng tiền</th>
                            <th>Trạng thái</th>
                            <th>Số SP</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (orders != null && !orders.isEmpty()) { %>
                            <% for (Order order : orders) { %>
                                <tr>
                                    <td data-label="Mã ĐH">#<%= order.getId() %></td>
                                    <td data-label="Khách hàng">
                                        <div class="customer-info">
                                            <div class="customer-name"><%= order.getCustomerName() != null ? order.getCustomerName() : order.getCustomerUsername() %></div>
                                            <div class="customer-email"><%= order.getCustomerEmail() %></div>
                                            <div class="customer-phone"><%= order.getCustomerPhone() %></div>
                                        </div>
                                    </td>
                                    <td data-label="Ngày đặt"><%= dateFormat.format(order.getOrderDate()) %></td>
                                    <td data-label="Tổng tiền"><%= String.format("%,.0f", order.getTotalAmount()) %>đ</td>
                                    <td data-label="Trạng thái">
                                        <span class="status-badge" style="background-color: <%= order.getStatusColor() %>">
                                            <%= order.getStatusDisplayName() %>
                                        </span>
                                    </td>
                                    <td data-label="Số SP"><%= order.getTotalItems() %></td>
                                    <td data-label="Thao tác" class="action-buttons">
                                        <a href="<%= request.getContextPath() %>/OrderManagementServlet?action=view&orderId=<%= order.getId() %>" 
                                           class="view-btn" title="Xem chi tiết">
                                            <i class="fas fa-eye"></i>
                                        </a>
                                        <a href="<%= request.getContextPath() %>/OrderManagementServlet?action=edit&orderId=<%= order.getId() %>" 
                                           class="edit-btn" title="Chỉnh sửa">
                                            <i class="fas fa-edit"></i>
                                        </a>
                                        <button type="button" class="status-btn" 
                                                onclick="showStatusModal(<%= order.getId() %>, '<%= order.getStatus() %>')"
                                                title="Cập nhật trạng thái">
                                            <i class="fas fa-sync-alt"></i>
                                        </button>
                                    </td>
                                </tr>
                            <% } %>
                        <% } else { %>
                            <tr>
                                <td colspan="7" class="no-data">Không có đơn hàng nào để hiển thị.</td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </main>
    </div>

    <%-- Modal cập nhật trạng thái --%>
    <div id="statusModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3>Cập nhật trạng thái đơn hàng</h3>
                <span class="close">&times;</span>
            </div>
            <form id="updateStatusForm" action="<%= request.getContextPath() %>/OrderManagementServlet" method="post">
                <input type="hidden" name="action" value="updateStatus">
                <input type="hidden" id="orderId" name="orderId">
                
                <div class="form-group">
                    <label for="newStatus">Trạng thái mới:</label>
                    <select id="newStatus" name="status" required>
                        <option value="Pending">Chờ xử lý</option>
                        <option value="Processing">Đang xử lý</option>
                        <option value="Shipped">Đang Giao</option>
                        <option value="Delivered">Đã nhận hàng</option>
                        <option value="Cancelled">Đã hủy</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="trackingNumber">Mã theo dõi:</label>
                    <input type="text" id="trackingNumber" name="trackingNumber" placeholder="Nhập mã theo dõi (nếu có)">
                </div>
                
                <div class="form-group">
                    <label for="notes">Ghi chú:</label>
                    <textarea id="notes" name="notes" rows="3" placeholder="Ghi chú về đơn hàng"></textarea>
                </div>
                
                <div class="form-actions">
                    <button type="submit" class="submit-btn">
                        <i class="fas fa-save"></i> Cập nhật
                    </button>
                    <button type="button" class="cancel-btn" onclick="closeStatusModal()">
                        <i class="fas fa-times"></i> Hủy
                    </button>
                </div>
            </form>
        </div>
    </div>

    <style>
        /* CSS cho Navbar và Sidebar từ manageAccounts */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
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

        body {
            font-family: 'Arial', sans-serif;
            line-height: 1.6;
            color: #333;
            background: #f4f7f6;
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
            background: #2c3e50;
            color: white;
            padding: 2rem 0;
            box-shadow: 2px 0 10px rgba(0,0,0,0.1);
            min-height: calc(100vh - 80px);
            position: sticky;
            top: 80px;
            align-self: flex-start;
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

        /* Order Management Specific Styles */
        .order-stats {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1rem;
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

        .order-filter {
            background: #f8f9fa;
            padding: 1.5rem;
            border-radius: 10px;
            margin-bottom: 2rem;
            border: 1px solid #e9ecef;
        }

        .filter-group {
            display: flex;
            align-items: center;
            gap: 1rem;
        }

        .filter-group label {
            font-weight: bold;
            color: #495057;
        }

        .filter-group select {
            padding: 0.5rem;
            border: 1px solid #ddd;
            border-radius: 5px;
            min-width: 150px;
        }

        .filter-btn {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            padding: 0.5rem 1rem;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: bold;
        }

        .customer-info {
            display: flex;
            flex-direction: column;
            gap: 2px;
        }

        .customer-name {
            font-weight: bold;
            color: #333;
        }

        .customer-email, .customer-phone {
            font-size: 0.85em;
            color: #666;
        }

        .status-badge {
            padding: 4px 8px;
            border-radius: 12px;
            color: white;
            font-size: 0.85em;
            font-weight: bold;
            text-align: center;
            min-width: 80px;
        }

        .action-buttons {
            display: flex;
            gap: 5px;
            justify-content: center;
        }

        .view-btn, .edit-btn, .status-btn {
            padding: 6px 10px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 0.9em;
            text-decoration: none;
            color: white;
            transition: opacity 0.3s ease;
        }

        .view-btn { background-color: #17a2b8; }
        .edit-btn { background-color: #28a745; }
        .status-btn { background-color: #ffc107; color: #333; }

        .view-btn:hover, .edit-btn:hover, .status-btn:hover {
            opacity: 0.8;
        }

        .no-data {
            text-align: center;
            color: #666;
            font-style: italic;
            padding: 2rem;
        }

        /* Table Styles */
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

        /* Modal Styles */
        .modal {
            display: none;
            position: fixed;
            z-index: 1000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0,0,0,0.5);
        }

        .modal-content {
            background-color: #fefefe;
            margin: 5% auto;
            padding: 0;
            border-radius: 10px;
            width: 90%;
            max-width: 500px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.3);
        }

        .modal-header {
            padding: 1.5rem;
            border-bottom: 1px solid #e9ecef;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .modal-header h3 {
            margin: 0;
            color: #333;
        }

        .close {
            color: #aaa;
            font-size: 28px;
            font-weight: bold;
            cursor: pointer;
        }

        .close:hover {
            color: #000;
        }

        .modal form {
            padding: 1.5rem;
        }

        .form-group {
            margin-bottom: 1rem;
        }

        .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: bold;
            color: #495057;
        }

        .form-group input, .form-group select, .form-group textarea {
            width: 100%;
            padding: 0.8rem;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 1rem;
        }

        .form-actions {
            display: flex;
            gap: 1rem;
            justify-content: flex-end;
            margin-top: 1.5rem;
        }

        .submit-btn, .cancel-btn {
            padding: 0.8rem 1.5rem;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: bold;
        }

        .submit-btn {
            background: #28a745;
            color: white;
        }

        .cancel-btn {
            background: #6c757d;
            color: white;
        }

        .submit-btn:hover {
            background: #218838;
        }

        .cancel-btn:hover {
            background: #5a6268;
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

        /* Responsive Design for Admin Panel */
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
            }
            .order-stats {
                grid-template-columns: 1fr !important;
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
        
        /* Responsive cho bảng danh sách đơn hàng */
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
            
            .customer-info {
                flex-direction: column !important;
                align-items: flex-start !important;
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

    <script>
        // Modal functionality
        const modal = document.getElementById('statusModal');
        const closeBtn = document.getElementsByClassName('close')[0];

        function showStatusModal(orderId, currentStatus) {
            document.getElementById('orderId').value = orderId;
            document.getElementById('newStatus').value = currentStatus;
            modal.style.display = 'block';
        }

        function closeStatusModal() {
            modal.style.display = 'none';
        }

        closeBtn.onclick = closeStatusModal;

        window.onclick = function(event) {
            if (event.target == modal) {
                closeStatusModal();
            }
        }

        // Auto-hide messages
        document.addEventListener('DOMContentLoaded', function() {
            const messages = document.querySelectorAll('.message');
            messages.forEach(message => {
                setTimeout(() => {
                    message.style.opacity = '0';
                    setTimeout(() => {
                        message.style.display = 'none';
                    }, 300);
                }, 5000);
            });
        });
    </script>
</body>
</html> 