<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Order" %>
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
    List<Order> orders = (List<Order>) request.getAttribute("orders");
    String message = (String) request.getAttribute("message");
    String messageType = (String) request.getAttribute("messageType");
    String error = (String) request.getAttribute("error");
    
    SimpleDateFormat dateFormat = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    NumberFormat nf = NumberFormat.getInstance();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Lịch sử Đơn hàng - <%= user != null ? user.getFullName() : "User" %></title>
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
            max-width: 1200px;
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
            font-size: 2.5em;
            margin-bottom: 10px;
        }
        
        .header p {
            font-size: 1.1em;
            opacity: 0.9;
        }
        
        .user-info {
            background: #f8f9fa;
            padding: 20px 30px;
            border-bottom: 1px solid #eee;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
        }
        
        .user-details {
            display: flex;
            align-items: center;
            gap: 15px;
        }
        
        .user-avatar {
            width: 50px;
            height: 50px;
            background: linear-gradient(45deg, #667eea, #764ba2);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #fff;
            font-size: 1.5em;
            font-weight: bold;
        }
        
        .user-text h3 {
            color: #333;
            margin-bottom: 5px;
        }
        
        .user-text p {
            color: #666;
            font-size: 0.9em;
        }
        
        .nav-buttons {
            display: flex;
            gap: 10px;
        }
        
        .btn {
            padding: 10px 20px;
            border: none;
            border-radius: 8px;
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
        
        .message {
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
            font-weight: 600;
        }
        
        .message.success {
            background: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }
        
        .message.error {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
        
        .message.info {
            background: #d1ecf1;
            color: #0c5460;
            border: 1px solid #bee5eb;
        }
        
        .orders-section {
            margin-bottom: 30px;
        }
        
        .section-title {
            font-size: 1.8em;
            color: #333;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .orders-grid {
            display: grid;
            gap: 20px;
        }
        
        .order-card {
            background: #fff;
            border: 1px solid #e9ecef;
            border-radius: 12px;
            padding: 20px;
            transition: all 0.3s ease;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }
        
        .order-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 8px 25px rgba(0,0,0,0.1);
        }
        
        .order-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 15px;
            padding-bottom: 15px;
            border-bottom: 1px solid #eee;
        }
        
        .order-id {
            font-size: 1.2em;
            font-weight: bold;
            color: #667eea;
        }
        
        .order-date {
            color: #666;
            font-size: 0.9em;
        }
        
        .order-status {
            padding: 6px 12px;
            border-radius: 20px;
            color: #fff;
            font-weight: 600;
            font-size: 0.85em;
        }
        
        .order-details {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 15px;
        }
        
        .detail-item {
            display: flex;
            flex-direction: column;
        }
        
        .detail-label {
            font-size: 0.85em;
            color: #666;
            margin-bottom: 5px;
        }
        
        .detail-value {
            font-weight: 600;
            color: #333;
        }
        
        .order-total {
            font-size: 1.3em;
            font-weight: bold;
            color: #667eea;
            text-align: right;
            padding-top: 15px;
            border-top: 1px solid #eee;
        }
        
        .no-orders {
            text-align: center;
            padding: 60px 20px;
            color: #666;
        }
        
        .no-orders i {
            font-size: 4em;
            color: #ddd;
            margin-bottom: 20px;
        }
        
        .no-orders h3 {
            margin-bottom: 10px;
            color: #333;
        }
        
        .no-orders p {
            margin-bottom: 20px;
        }
        
        @media (max-width: 768px) {
            .header h1 {
                font-size: 2em;
            }
            
            .user-info {
                flex-direction: column;
                text-align: center;
            }
            
            .nav-buttons {
                justify-content: center;
            }
            
            .order-header {
                flex-direction: column;
                gap: 10px;
                text-align: center;
            }
            
            .order-details {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1><i class="fas fa-shopping-bag"></i> Lịch sử Đơn hàng</h1>
            <p>Xem tất cả đơn hàng của bạn</p>
        </div>
        
        <div class="user-info">
            <div class="user-details">
                <div class="user-avatar">
                    <%= user != null && user.getFullName() != null ? user.getFullName().charAt(0) : "U" %>
                </div>
                <div class="user-text">
                    <h3><%= user != null ? user.getFullName() : "User" %></h3>
                    <p><%= user != null ? user.getEmail() : "" %></p>
                </div>
            </div>
            <div class="nav-buttons">
                <a href="<%= request.getContextPath() %>/home" class="btn btn-secondary">
                    <i class="fas fa-home"></i> Trang chủ
                </a>
                <a href="<%= request.getContextPath() %>/cart.jsp" class="btn btn-primary">
                    <i class="fas fa-shopping-cart"></i> Giỏ hàng
                </a>
            </div>
        </div>
        
        <div class="content">
            <% if (message != null) { %>
                <div class="message <%= messageType != null ? messageType : "info" %>">
                    <%= message %>
                </div>
            <% } %>
            
            <% if (error != null) { %>
                <div class="message error">
                    <%= error %>
                </div>
            <% } %>
            
            <div class="orders-section">
                <h2 class="section-title">
                    <i class="fas fa-list"></i>
                    Đơn hàng của bạn (<%= orders != null ? orders.size() : 0 %>)
                </h2>
                
                <% if (orders != null && !orders.isEmpty()) { %>
                    <div class="orders-grid">
                        <% for (Order order : orders) { %>
                            <div class="order-card">
                                <div class="order-header">
                                    <div>
                                        <div class="order-id">#<%= order.getId() %></div>
                                        <div class="order-date">
                                            <i class="fas fa-calendar"></i>
                                            <%= dateFormat.format(order.getOrderDate()) %>
                                        </div>
                                    </div>
                                    <span class="order-status" style="background-color: <%= order.getStatusColor() %>">
                                        <%= order.getStatusDisplayName() %>
                                    </span>
                                </div>
                                
                                <div class="order-details">
                                    <div class="detail-item">
                                        <span class="detail-label">Địa chỉ giao hàng:</span>
                                        <span class="detail-value"><%= order.getShippingAddress() %></span>
                                    </div>
                                    <div class="detail-item">
                                        <span class="detail-label">Số điện thoại:</span>
                                        <span class="detail-value"><%= order.getCustomerPhone() %></span>
                                    </div>
                                    <div class="detail-item">
                                        <span class="detail-label">Số sản phẩm:</span>
                                        <span class="detail-value"><%= order.getTotalItems() %> sản phẩm</span>
                                    </div>
                                </div>
                                
                                <div class="order-total">
                                    Tổng tiền: <%= nf.format(order.getTotalAmount()) %>đ
                                </div>
                                
                                <div style="text-align: center; margin-top: 15px; padding-top: 15px; border-top: 1px solid #eee;">
                                    <% if ("Pending".equals(order.getStatus()) || "Chờ xử lý".equals(order.getStatusDisplayName())) { %>
                                        <form action="<%= request.getContextPath() %>/CancelOrderServlet" method="post" style="display:inline-block;">
                                            <input type="hidden" name="orderId" value="<%= order.getId() %>" />
                                            <button type="submit" class="btn btn-secondary" onclick="return confirm('Bạn chắc chắn muốn hủy đơn hàng này?');">
                                                <i class="fas fa-times"></i> Hủy đơn hàng
                                            </button>
                                        </form>
                                    <% } %>
                                </div>
                            </div>
                        <% } %>
                    </div>
                <% } else { %>
                    <div class="no-orders">
                        <i class="fas fa-shopping-bag"></i>
                        <h3>Chưa có đơn hàng nào</h3>
                        <p>Bạn chưa đặt hàng nào. Hãy khám phá sản phẩm và đặt hàng ngay!</p>
                        <a href="<%= request.getContextPath() %>/trangchu.jsp" class="btn btn-primary">
                            <i class="fas fa-shopping-cart"></i> Mua sắm ngay
                        </a>
                    </div>
                <% } %>
            </div>
        </div>
    </div>
</body>
</html> 