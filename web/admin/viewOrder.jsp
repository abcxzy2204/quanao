<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Order" %>
<%@ page import="model.OrderItem" %>
<%@ page import="dal.OrderDAO" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.text.NumberFormat" %>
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

    // Lấy đơn hàng từ request
    Order order = (Order) request.getAttribute("order");
    
    if (order == null) {
        response.sendRedirect(request.getContextPath() + "/OrderManagementServlet?error=Không tìm thấy đơn hàng.");
        return;
    }
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    NumberFormat nf = NumberFormat.getInstance();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chi tiết Đơn hàng #<%= order.getId() %> - Admin</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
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

        /* Admin Layout */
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

        /* Order Detail Styles */
        .order-detail-container {
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 4px 24px rgba(0,0,0,0.08);
            margin-bottom: 20px;
            overflow: hidden;
        }
        
        .order-header {
            background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
            color: #fff;
            padding: 20px;
        }
        
        .order-header h2 {
            margin: 0;
            font-size: 1.5em;
        }
        
        .order-info {
            padding: 20px;
        }
        
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
            margin-bottom: 20px;
        }
        
        .info-section {
            background: #f8f9fa;
            padding: 15px;
            border-radius: 8px;
            border-left: 4px solid #667eea;
        }
        
        .info-section h3 {
            margin: 0 0 10px 0;
            color: #333;
            font-size: 1.1em;
        }
        
        .info-item {
            margin-bottom: 8px;
        }
        
        .info-label {
            font-weight: 600;
            color: #666;
        }
        
        .info-value {
            color: #333;
        }
        
        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 20px;
            color: #fff;
            font-weight: 600;
            font-size: 0.9em;
        }
        
        .order-items {
            padding: 20px;
        }
        
        .order-items h3 {
            margin: 0 0 20px 0;
            color: #333;
        }
        
        .item-table {
            width: 100%;
            border-collapse: collapse;
            margin-bottom: 20px;
        }
        
        .item-table th,
        .item-table td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #eee;
        }
        
        .item-table th {
            background: #f8f9fa;
            font-weight: 600;
            color: #333;
        }
        
        .product-image {
            width: 60px;
            height: 60px;
            object-fit: cover;
            border-radius: 8px;
        }
        
        .total-section {
            background: #f8f9fa;
            padding: 20px;
            border-top: 1px solid #eee;
        }
        
        .total-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 10px;
        }
        
        .total-row.final {
            font-size: 1.2em;
            font-weight: bold;
            color: #667eea;
            border-top: 2px solid #667eea;
            padding-top: 10px;
        }
        
        .action-buttons {
            padding: 20px;
            border-top: 1px solid #eee;
            display: flex;
            gap: 10px;
            justify-content: flex-end;
        }
        
        .btn {
            padding: 10px 20px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-weight: 600;
            transition: all 0.3s ease;
        }
        
        .btn-primary {
            background: #667eea;
            color: #fff;
        }
        
        .btn-primary:hover {
            background: #5a6fd8;
        }
        
        .btn-secondary {
            background: #6c757d;
            color: #fff;
        }
        
        .btn-secondary:hover {
            background: #5a6268;
        }
        
        .btn-success {
            background: #28a745;
            color: #fff;
        }
        
        .btn-success:hover {
            background: #218838;
        }

        /* Modal Styles */
        .modal {
            display: none;
            position: fixed;
            z-index: 1001;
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
            box-shadow: 0 5px 25px rgba(0,0,0,0.2);
            animation: modalSlideIn 0.3s ease;
        }

        @keyframes modalSlideIn {
            from {
                opacity: 0;
                transform: translateY(-50px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .modal-header {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            padding: 20px;
            border-radius: 10px 10px 0 0;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .modal-header h3 {
            margin: 0;
            font-size: 1.3em;
        }

        .close {
            color: white;
            font-size: 28px;
            font-weight: bold;
            cursor: pointer;
            transition: opacity 0.3s ease;
        }

        .close:hover {
            opacity: 0.7;
        }

        .form-group {
            padding: 20px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #333;
        }

        .form-group select {
            width: 100%;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 6px;
            font-size: 1em;
            background: white;
        }

        .form-group select:focus {
            outline: none;
            border-color: #667eea;
            box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
        }

        .form-actions {
            padding: 20px;
            border-top: 1px solid #eee;
            display: flex;
            gap: 10px;
            justify-content: flex-end;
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
            .info-grid {
                grid-template-columns: 1fr !important;
            }
            .action-buttons {
                flex-direction: column !important;
            }
            .action-buttons .btn {
                width: 100% !important;
                justify-content: center !important;
            }
            .modal-content {
                margin: 10% auto;
                width: 95%;
            }

            .form-actions {
                flex-direction: column;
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
            .order-header {
                padding: 15px !important;
            }
            .order-header h2 {
                font-size: 1.3em !important;
            }
            .order-info {
                padding: 15px !important;
            }
            .info-section {
                padding: 15px !important;
            }
            .info-section h3 {
                font-size: 1.1em !important;
            }
            .form-group {
                padding: 15px !important;
            }
            .form-actions {
                padding: 15px !important;
                flex-direction: column !important;
            }
            .form-actions .btn {
                width: 100% !important;
                margin-bottom: 10px !important;
            }
            
            /* Responsive cho bảng sản phẩm */
            .item-table {
                display: block !important;
                width: 100% !important;
            }
            
            .item-table thead {
                display: none !important;
            }
            
            .item-table tbody {
                display: block !important;
                width: 100% !important;
            }
            
            .item-table tr {
                display: block !important;
                margin-bottom: 20px !important;
                padding: 15px !important;
                border: 1px solid #eee !important;
                border-radius: 8px !important;
                background: #f8f9fa !important;
                position: relative !important;
            }
            
            .item-table td {
                display: block !important;
                padding: 8px 0 !important;
                text-align: left !important;
                border: none !important;
                position: relative !important;
                padding-left: 120px !important;
            }
            
            .item-table td:first-child {
                padding-left: 0 !important;
                text-align: center !important;
                margin-bottom: 15px !important;
            }
            
            .item-table td::before {
                content: attr(data-label) !important;
                position: absolute !important;
                left: 0 !important;
                top: 8px !important;
                font-weight: 600 !important;
                color: #666 !important;
                width: 110px !important;
            }
            
            .item-table td:first-child::before {
                display: none !important;
            }
            
            .product-image {
                width: 80px !important;
                height: 80px !important;
                object-fit: cover !important;
                border-radius: 8px !important;
                margin: 0 auto !important;
                display: block !important;
            }
            
            .total-section {
                margin-top: 20px !important;
                padding: 15px !important;
            }
        }
        @media (max-width: 480px) {
            .item-table tr {
                margin-bottom: 15px !important;
                padding: 12px !important;
            }
            
            .item-table td {
                padding: 6px 0 !important;
                padding-left: 100px !important;
                font-size: 0.9em !important;
            }
            
            .item-table td::before {
                width: 90px !important;
                font-size: 0.85em !important;
            }
            
            .product-image {
                width: 70px !important;
                height: 70px !important;
            }
            
            .order-items h3 {
                font-size: 1.2em !important;
                margin-bottom: 15px !important;
            }
            
            .total-section {
                margin-top: 15px !important;
                padding: 12px !important;
            }
            
            .total-row.final {
                font-size: 1.1em !important;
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
            <div class="order-detail-container">
                <div class="order-header">
                    <h2><i class="fas fa-shopping-cart"></i> Chi tiết Đơn hàng #<%= order.getId() %></h2>
                </div>

                <div class="order-info">
                    <div class="info-grid">
                        <div class="info-section">
                            <h3><i class="fas fa-user"></i> Thông tin Khách hàng</h3>
                            <div class="info-item">
                                <span class="info-label">Tên khách hàng:</span>
                                <span class="info-value"><%= order.getCustomerName() != null ? order.getCustomerName() : order.getCustomerUsername() %></span>
                            </div>
                            <div class="info-item">
                                <span class="info-label">Email:</span>
                                <span class="info-value"><%= order.getCustomerEmail() != null ? order.getCustomerEmail() : "N/A" %></span>
                            </div>
                            <div class="info-item">
                                <span class="info-label">Số điện thoại:</span>
                                <span class="info-value"><%= order.getCustomerPhone() %></span>
                            </div>
                            <div class="info-item">
                                <span class="info-label">Địa chỉ giao hàng:</span>
                                <span class="info-value"><%= order.getShippingAddress() %></span>
                            </div>
                        </div>

                        <div class="info-section">
                            <h3><i class="fas fa-info-circle"></i> Thông tin Đơn hàng</h3>
                            <div class="info-item">
                                <span class="info-label">Mã đơn hàng:</span>
                                <span class="info-value">#<%= order.getId() %></span>
                            </div>
                            <div class="info-item">
                                <span class="info-label">Ngày đặt hàng:</span>
                                <span class="info-value"><%= dateFormat.format(order.getOrderDate()) %></span>
                            </div>
                            <div class="info-item">
                                <span class="info-label">Trạng thái:</span>
                                <span class="status-badge" style="background-color: <%= order.getStatusColor() %>">
                                    <%= order.getStatusDisplayName() %>
                                </span>
                            </div>
                            <div class="info-item">
                                <span class="info-label">Tổng tiền:</span>
                                <span class="info-value"><%= nf.format(order.getTotalAmount()) %>đ</span>
                            </div>
                        </div>
                    </div>

                    <% if (order.getNotes() != null && !order.getNotes().trim().isEmpty()) { %>
                    <div class="info-section">
                        <h3><i class="fas fa-sticky-note"></i> Ghi chú</h3>
                        <p><%= order.getNotes() %></p>
                    </div>
                    <% } %>
                </div>

                <div class="order-items">
                    <h3><i class="fas fa-boxes"></i> Chi tiết Sản phẩm</h3>
                    <table class="item-table">
                        <thead>
                            <tr>
                                <th>Hình ảnh</th>
                                <th>Tên sản phẩm</th>
                                <th>Giá</th>
                                <th>Số lượng</th>
                                <th>Thành tiền</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (order.getItems() != null && !order.getItems().isEmpty()) { %>
                                <% for (OrderItem item : order.getItems()) { %>
                                    <tr>
                                        <td data-label="Hình ảnh">
                                            <% if (item.getProductImage() != null && !item.getProductImage().isEmpty()) { %>
                                                <img src="<%= request.getContextPath() %>/<%= item.getProductImage() %>" 
                                                     alt="<%= item.getProductName() %>" class="product-image">
                                            <% } else { %>
                                                <div class="product-image" style="background: #f0f0f0; display: flex; align-items: center; justify-content: center;">
                                                    <i class="fas fa-image" style="color: #ccc;"></i>
                                                </div>
                                            <% } %>
                                        </td>
                                        <td data-label="Tên sản phẩm"><%= item.getProductName() != null ? item.getProductName() : "Sản phẩm #" + item.getProductId() %></td>
                                        <td data-label="Giá"><%= nf.format(item.getPrice()) %>đ</td>
                                        <td data-label="Số lượng"><%= item.getQuantity() %></td>
                                        <td data-label="Thành tiền"><%= nf.format(item.getSubtotal()) %>đ</td>
                                    </tr>
                                <% } %>
                            <% } else { %>
                                <tr>
                                    <td colspan="5" style="text-align: center; color: #666;">Không có sản phẩm nào</td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>

                    <div class="total-section">
                        <div class="total-row final">
                            <span>Tổng cộng:</span>
                            <span><%= nf.format(order.getTotalAmount()) %>đ</span>
                        </div>
                    </div>
                </div>

                <div class="action-buttons">
                    <a href="<%= request.getContextPath() %>/OrderManagementServlet" class="btn btn-secondary">
                        <i class="fas fa-arrow-left"></i> Quay lại
                    </a>
                    <a href="<%= request.getContextPath() %>/OrderManagementServlet?action=edit&orderId=<%= order.getId() %>" 
                       class="btn btn-primary">
                        <i class="fas fa-edit"></i> Chỉnh sửa
                    </a>
                    <button type="button" class="btn btn-success" 
                            onclick="showStatusModal(<%= order.getId() %>, '<%= order.getStatus() %>')">
                        <i class="fas fa-sync-alt"></i> Cập nhật trạng thái
                    </button>
                </div>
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
                <input type="hidden" name="orderId" id="modalOrderId">
                <div class="form-group">
                    <label for="newStatus">Trạng thái mới:</label>
                    <select id="newStatus" name="newStatus" required>
                        <option value="Pending">Chờ xử lý</option>
                        <option value="Processing">Đang xử lý</option>
                        <option value="Shipped">Đang Giao</option>
                        <option value="Delivered">Đã nhận hàng</option>
                        <option value="Cancelled">Đã hủy</option>
                    </select>
                </div>
                <div class="form-actions">
                    <button type="button" class="btn btn-secondary" onclick="closeModal()">Hủy</button>
                    <button type="submit" class="btn btn-primary">Cập nhật</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function showStatusModal(orderId, currentStatus) {
            document.getElementById('modalOrderId').value = orderId;
            document.getElementById('newStatus').value = currentStatus;
            document.getElementById('statusModal').style.display = 'block';
        }

        function closeModal() {
            document.getElementById('statusModal').style.display = 'none';
        }

        // Đóng modal khi click bên ngoài
        window.onclick = function(event) {
            var modal = document.getElementById('statusModal');
            if (event.target == modal) {
                closeModal();
            }
        }

        // Đóng modal khi click vào nút X
        document.querySelector('.close').onclick = function() {
            closeModal();
        }
    </script>
</body>
</html> 