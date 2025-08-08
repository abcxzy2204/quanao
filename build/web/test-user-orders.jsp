<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="model.User" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Test User Orders</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 20px;
            background: #f5f5f5;
        }
        .container {
            max-width: 800px;
            margin: 0 auto;
            background: white;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .test-section {
            margin-bottom: 20px;
            padding: 15px;
            border: 1px solid #ddd;
            border-radius: 5px;
        }
        .test-section h3 {
            margin-top: 0;
            color: #333;
        }
        .btn {
            display: inline-block;
            padding: 10px 20px;
            background: #007bff;
            color: white;
            text-decoration: none;
            border-radius: 5px;
            margin: 5px;
        }
        .btn:hover {
            background: #0056b3;
        }
        .info {
            background: #d1ecf1;
            border: 1px solid #bee5eb;
            color: #0c5460;
            padding: 10px;
            border-radius: 5px;
            margin-bottom: 15px;
        }
        .error {
            background: #f8d7da;
            border: 1px solid #f5c6cb;
            color: #721c24;
            padding: 10px;
            border-radius: 5px;
            margin-bottom: 15px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>Test User Orders Feature</h1>
        
        <%
            HttpSession session = request.getSession(false);
            User user = null;
            if (session != null) {
                user = (User) session.getAttribute("user");
            }
        %>
        
        <% if (user != null) { %>
            <div class="info">
                <strong>User đã đăng nhập:</strong><br>
                ID: <%= user.getUserId() %><br>
                Username: <%= user.getUsername() %><br>
                Full Name: <%= user.getFullName() %><br>
                Email: <%= user.getEmail() %><br>
                Role: <%= user.getRole() %>
            </div>
            
            <div class="test-section">
                <h3>Test User Orders</h3>
                <p>Click vào link bên dưới để test tính năng xem đơn hàng:</p>
                <a href="<%= request.getContextPath() %>/user-orders" class="btn">Xem Đơn hàng của tôi</a>
            </div>
            
            <div class="test-section">
                <h3>Test User Order Detail</h3>
                <p>Test xem chi tiết đơn hàng (cần có order ID):</p>
                <form action="<%= request.getContextPath() %>/user-order-detail" method="get">
                    <label for="orderId">Order ID:</label>
                    <input type="number" id="orderId" name="id" required style="padding: 5px; margin: 5px;">
                    <button type="submit" class="btn">Xem Chi tiết</button>
                </form>
            </div>
            
        <% } else { %>
            <div class="error">
                <strong>Chưa đăng nhập!</strong><br>
                Vui lòng đăng nhập để test tính năng này.
            </div>
            
            <div class="test-section">
                <h3>Đăng nhập</h3>
                <a href="<%= request.getContextPath() %>/taikhoan.jsp" class="btn">Đăng nhập</a>
                <a href="<%= request.getContextPath() %>/dangky.jsp" class="btn">Đăng ký</a>
            </div>
        <% } %>
        
        <div class="test-section">
            <h3>Test Session Info</h3>
            <p><strong>Session ID:</strong> <%= session != null ? session.getId() : "No session" %></p>
            <p><strong>Logged In User:</strong> <%= session != null ? session.getAttribute("loggedInUser") : "None" %></p>
            <p><strong>User ID:</strong> <%= session != null ? session.getAttribute("userId") : "None" %></p>
            <p><strong>Full Name:</strong> <%= session != null ? session.getAttribute("fullName") : "None" %></p>
            <p><strong>User Role:</strong> <%= session != null ? session.getAttribute("userRole") : "None" %></p>
            <p><strong>Is Admin:</strong> <%= session != null ? session.getAttribute("isAdmin") : "None" %></p>
        </div>
        
        <div class="test-section">
            <h3>Navigation</h3>
            <a href="<%= request.getContextPath() %>/trangchu.jsp" class="btn">Trang chủ</a>
            <a href="<%= request.getContextPath() %>/taikhoan.jsp" class="btn">Đăng nhập</a>
            <% if (session != null) { %>
                <a href="<%= request.getContextPath() %>/LogoutServlet" class="btn">Đăng xuất</a>
            <% } %>
        </div>
    </div>
</body>
</html> 