<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="model.Order" %>
<%@ page import="model.OrderItem" %>
<%@ page import="model.User" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.text.NumberFormat" %>
<%
    HttpSession currentSession = request.getSession(false);
    if (currentSession == null || currentSession.getAttribute("loggedInUser") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp?error=Vui lòng đăng nhập để xem đơn hàng.");
        return;
    }
    
    User user = (User) request.getAttribute("user");
    Order order = (Order) request.getAttribute("order");
    String error = (String) request.getAttribute("error");
    
    if (order == null) {
        response.sendRedirect(request.getContextPath() + "/user-orders?error=Không tìm thấy đơn hàng.");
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
    <title>Chi tiết Đơn hàng #<%= order.getId() %> - <%= user != null ? user.getFullName() : "User" %></title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        
        .container {
            max-width: 1000px;
            margin: 0 auto;
            background: #fff;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
            overflow: hidden;
        }
        
        .header {
            background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
            color: #fff;
            padding: 30px;
            text-align: center;
        }
        
        .header h1 {
            font-size: 2.2em;
            margin-bottom: 10px;
        }
        
        .header p {
            font-size: 1.1em;
            opacity: 0.9;
        }
        
        .nav-bar {
            background: #f8f9fa;
            padding: 15px 30px;
            border-bottom: 1px solid #eee;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
        }
        
        .breadcrumb {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 0.9em;
        }
        
        .breadcrumb a {
            color: #667eea;
            text-decoration: none;
        }
        
        .breadcrumb a:hover {
            text-decoration: underline;
        }
        
        .nav-buttons {
            display: flex;
            gap: 10px;
        }
        
        .btn {
            padding: 8px 16px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-weight: 600;
            transition: all 0.3s ease;
            font-size: 0.9em;
        }
        
        .btn-primary {
            background: #667eea;
            color: #fff;
        }
        
        .btn-primary:hover {
            background: #5a6fd8;
            transform: translateY(-2px);
        }
        
        .btn-secondary {
            background: #6c757d;
            color: #fff;
        }
        
        .btn-secondary:hover {
            background: #5a6268;
            transform: translateY(-2px);
        }
        
        .content {
            padding: 30px;
        }
        
        .error-message {
            background: #f8d7da;
            color: #721c24;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            border: 1px solid #f5c6cb;
        }
        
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
        
        @media (max-width: 768px) {
            .header h1 {
                font-size: 1.8em;
            }
            
            .nav-bar {
                flex-direction: column;
                text-align: center;
            }
            
            .nav-buttons {
                justify-content: center;
            }
            
            .info-grid {
                grid-template-columns: 1fr;
            }
            
            .item-table {
                font-size: 0.9em;
            }
            
            .item-table th,
            .item-table td {
                padding: 8px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1><i class="fas fa-shopping-cart"></i> Chi tiết Đơn hàng #<%= order.getId() %></h1>
            <p>Thông tin chi tiết về đơn hàng của bạn</p>
        </div>
        
        <div class="nav-bar">
            <div class="breadcrumb">
                <a href="<%= request.getContextPath() %>/trangchu.jsp">
                    <i class="fas fa-home"></i> Trang chủ
                </a>
                <span><i class="fas fa-chevron-right"></i></span>
                <a href="<%= request.getContextPath() %>/user-orders">Đơn hàng của tôi</a>
                <span><i class="fas fa-chevron-right"></i></span>
                <span>Chi tiết #<%= order.getId() %></span>
            </div>
            <div class="nav-buttons">
                <a href="<%= request.getContextPath() %>/user-orders" class="btn btn-secondary">
                    <i class="fas fa-arrow-left"></i> Quay lại
                </a>
                <a href="<%= request.getContextPath() %>/trangchu.jsp" class="btn btn-primary">
                    <i class="fas fa-home"></i> Trang chủ
                </a>
            </div>
        </div>
        
        <div class="content">
            <% if (error != null) { %>
                <div class="error-message">
                    <i class="fas fa-exclamation-triangle"></i> <%= error %>
                </div>
            <% } %>
            
            <div class="order-detail-container">
                <div class="order-header">
                    <h2><i class="fas fa-shopping-cart"></i> Đơn hàng #<%= order.getId() %></h2>
                </div>

                <div class="order-info">
                    <div class="info-grid">
                        <div class="info-section">
                            <h3><i class="fas fa-user"></i> Thông tin Giao hàng</h3>
                            <div class="info-item">
                                <span class="info-label">Tên khách hàng:</span>
                                <span class="info-value"><%= order.getCustomerName() != null ? order.getCustomerName() : user.getFullName() %></span>
                            </div>
                            <div class="info-item">
                                <span class="info-label">Email:</span>
                                <span class="info-value"><%= user.getEmail() %></span>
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
                                <span class="info-label">Số sản phẩm:</span>
                                <span class="info-value"><%= order.getTotalItems() %> sản phẩm</span>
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
                                        <td>
                                            <img src="<%= request.getContextPath() %>/thumb/product_<%= item.getProductId() %>.png" 
                                                 alt="Product" class="product-image" 
                                                 onerror="this.src='<%= request.getContextPath() %>/thumb/logo.png'">
                                        </td>
                                        <td><%= item.getProductName() != null ? item.getProductName() : "Sản phẩm #" + item.getProductId() %></td>
                                        <td><%= nf.format(item.getPrice()) %>đ</td>
                                        <td><%= item.getQuantity() %></td>
                                        <td><%= nf.format(item.getPrice() * item.getQuantity()) %>đ</td>
                                    </tr>
                                <% } %>
                            <% } else { %>
                                <tr>
                                    <td colspan="5" style="text-align: center; color: #666; font-style: italic;">
                                        Không có thông tin chi tiết sản phẩm
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>

                <div class="total-section">
                    <div class="total-row final">
                        <span>Tổng tiền đơn hàng:</span>
                        <span><%= nf.format(order.getTotalAmount()) %>đ</span>
                    </div>
                </div>

                <div class="action-buttons">
                    <a href="<%= request.getContextPath() %>/user-orders" class="btn btn-secondary">
                        <i class="fas fa-arrow-left"></i> Quay lại danh sách
                    </a>
                    <a href="<%= request.getContextPath() %>/trangchu.jsp" class="btn btn-primary">
                        <i class="fas fa-shopping-cart"></i> Tiếp tục mua sắm
                    </a>
                </div>
            </div>
        </div>
    </div>
</body>
</html> 