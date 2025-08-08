<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.LinkedHashMap" %>
<%@ page import="dal.ProductDAO" %>
<%@ page import="model.Product" %>
<%@ page import="java.text.NumberFormat" %>
<%
    // Debug: Print session information
    System.out.println("=== DEBUG SESSION INFO ===");
    System.out.println("Session ID: " + session.getId());
    System.out.println("loggedInUser: " + session.getAttribute("loggedInUser"));
    System.out.println("fullName: " + session.getAttribute("fullName"));
    System.out.println("userRole: " + session.getAttribute("userRole"));
    System.out.println("isAdmin: " + session.getAttribute("isAdmin"));
    System.out.println("cart: " + session.getAttribute("cart"));
    System.out.println("buyNowProduct: " + session.getAttribute("buyNowProduct"));
    System.out.println("==========================");
    
    // Check if user is logged in
    if (session.getAttribute("loggedInUser") == null) {
        System.out.println("User not logged in, redirecting to dangky.jsp");
        response.sendRedirect("dangky.jsp");
        return;
    }
    
    // Check if this is a buy now purchase or cart checkout
    Product buyNowProduct = (Product) session.getAttribute("buyNowProduct");
    Integer buyNowQuantity = (Integer) session.getAttribute("buyNowQuantity");
    Double buyNowTotal = (Double) session.getAttribute("buyNowTotal");
    
    boolean isBuyNow = buyNowProduct != null && buyNowQuantity != null && buyNowTotal != null;
    
    if (!isBuyNow) {
        // Regular cart checkout
        Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
        if (cart == null || cart.isEmpty()) {
            System.out.println("Cart is empty, redirecting to cart.jsp");
            response.sendRedirect("cart.jsp");
            return;
        }
    }
    
    ProductDAO productDAO = new ProductDAO();
    double total = 0;
    Map<Product, Integer> cartDetails = new java.util.LinkedHashMap<>();
    
    if (isBuyNow) {
        // Buy now scenario
        cartDetails.put(buyNowProduct, buyNowQuantity);
        total = buyNowTotal;
    } else {
        // Cart checkout scenario
        Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
        for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
            Product p = productDAO.getProductById(entry.getKey());
            if (p != null) {
                cartDetails.put(p, entry.getValue());
                total += p.getGia() * entry.getValue();
            }
        }
    }
    
    NumberFormat nf = NumberFormat.getInstance();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thông tin giao hàng</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link rel="stylesheet" href="admin/admin.css">
    <style>
        body { 
            font-family: 'Arial', sans-serif; 
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            margin: 0;
            padding: 0;
            min-height: 100vh;
        }

        /* Hamburger Menu Styles */
        .hamburger-toggle {
            display: none;
        }

        .hamburger-icon {
            display: none;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            width: 40px;
            height: 40px;
            cursor: pointer;
            position: absolute;
            top: 18px;
            right: 18px;
            z-index: 1200;
            background: rgba(255, 255, 255, 0.9);
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            transition: all 0.3s ease;
            will-change: transform;
        }

        .hamburger-icon:hover {
            background: rgba(255, 255, 255, 1);
            transform: scale(1.05);
            box-shadow: 0 4px 15px rgba(0,0,0,0.15);
        }

        .hamburger-icon span {
            display: block;
            width: 25px;
            height: 3px;
            margin: 3px 0;
            background: #667eea;
            border-radius: 2px;
            transition: all 0.3s ease;
            transform-origin: center;
        }

        /* Show hamburger on mobile */
        @media (max-width: 768px) {
            .hamburger-icon {
                display: flex;
            }
            
            /* Ẩn menu mặc định trên mobile */
            .navbar-center {
                display: none;
            }
            
            .menu-wrapper {
                position: fixed;
                top: 0;
                right: 0;
                width: 280px;
                height: 100vh;
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                box-shadow: -5px 0 20px rgba(0,0,0,0.2);
                transform: translateX(100%);
                transition: transform 0.4s cubic-bezier(0.25, 0.46, 0.45, 0.94);
                z-index: 1100;
                padding-top: 80px;
                overflow-y: auto;
                will-change: transform;
                backface-visibility: hidden;
                -webkit-transform: translateX(100%);
                -webkit-transition: -webkit-transform 0.4s cubic-bezier(0.25, 0.46, 0.45, 0.94);
            }
            
            #hamburger-toggle:checked ~ .menu-wrapper {
                transform: translateX(0);
                -webkit-transform: translateX(0);
            }
            
            /* Overlay khi menu mở */
            #hamburger-toggle:checked ~ .menu-overlay {
                opacity: 1;
                visibility: visible;
            }
            
            .menu-overlay {
                position: fixed;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                background: rgba(0,0,0,0.5);
                opacity: 0;
                visibility: hidden;
                transition: all 0.3s ease;
                z-index: 1050;
                will-change: opacity, visibility;
                backface-visibility: hidden;
            }
            
            .menu-list {
                flex-direction: column;
                gap: 0;
                align-items: stretch;
                padding: 0;
                margin: 0;
            }
            
            .menu-list li {
                width: 100%;
                margin: 0;
                border-bottom: 1px solid rgba(255,255,255,0.1);
            }
            
            .menu-list a {
                width: 100%;
                display: block;
                padding: 20px 25px;
                border-radius: 0;
                color: white;
                font-size: 16px;
                font-weight: 500;
                transition: all 0.3s ease;
                text-decoration: none;
                will-change: transform, background-color;
                backface-visibility: hidden;
            }
            
            .menu-list a:hover {
                background: rgba(255,255,255,0.1);
                color: white;
                transform: translateX(10px);
            }
            
            /* Dropdown trên mobile */
            .dropdown-content {
                position: static;
                display: none;
                background: rgba(255,255,255,0.1);
                box-shadow: none;
                border-radius: 0;
                margin-left: 20px;
            }
            
            .dropdown:hover .dropdown-content,
            .dropdown:focus .dropdown-content {
                display: block;
            }
            
            .dropdown-content a {
                padding: 15px 25px;
                border-top: 1px solid rgba(255,255,255,0.1);
                transition: all 0.3s ease;
                will-change: background-color;
            }
            
            /* Search trên mobile */
            .search {
                margin: 20px 25px;
                background: rgba(255,255,255,0.1);
                border-radius: 25px;
                padding: 10px 15px;
            }
            
            .search input {
                background: transparent;
                border: none;
                color: white;
                width: 100%;
                padding: 10px;
            }
            
            .search input::placeholder {
                color: rgba(255,255,255,0.7);
            }
            
            .search button {
                background: rgba(255,255,255,0.2);
                border: none;
                padding: 10px;
                border-radius: 50%;
                color: white;
            }
            
            /* Close button trong menu */
            .menu-close {
                position: absolute;
                top: 20px;
                right: 20px;
                background: none;
                border: none;
                color: white;
                font-size: 24px;
                cursor: pointer;
                padding: 10px;
                border-radius: 50%;
                transition: background 0.3s ease;
            }
            
            .menu-close:hover {
                background: rgba(255,255,255,0.1);
            }
            
            /* Ẩn navbar-center trên mobile */
            .navbar-center {
                display: none !important;
            }

            /* Ẩn cart desktop trên mobile */
            .cart-desktop {
                display: none !important;
            }

            /* Ẩn user info desktop trên mobile */
            .user-info-desktop {
                display: none !important;
            }

            /* Ẩn navbar-right trên mobile */
            .navbar-right {
                display: none !important;
            }
        }

        /* Desktop styles */
        @media (min-width: 769px) {
            .menu-wrapper, .hamburger-icon, .menu-overlay {
                display: none !important;
            }
            .navbar-right, .navbar-cart, .user-info-desktop, .cart-desktop {
                display: flex !important;
            }
        }

        /* User info mobile styles */
        @media (max-width: 768px) {
            .user-info-mobile {
                display: flex !important;
                align-items: center;
                gap: 10px;
                padding-left: 25px;
                font-size: 16px;
                color: #fff;
                font-weight: 500;
                min-height: 48px;
            }
            .user-info-mobile .fas {
                font-size: 1.2em;
                color: #fff;
            }
            .user-info-mobile span {
                margin-left: 0;
            }
        }
        .checkout-container { 
            max-width: 800px; 
            margin: 40px auto; 
            background: #fff; 
            border-radius: 12px; 
            box-shadow: 0 4px 24px rgba(0,0,0,0.08); 
            padding: 32px; 
        }
        h2 { 
            color: #764ba2; 
            text-align: center; 
            margin-bottom: 32px; 
        }
        .form-group { 
            margin-bottom: 20px; 
        }
        label { 
            display: block; 
            margin-bottom: 8px; 
            font-weight: 600; 
            color: #333; 
        }
        input[type="text"], textarea { 
            width: 100%; 
            padding: 12px; 
            border: 1px solid #ddd; 
            border-radius: 6px; 
            font-size: 14px; 
        }
        textarea { 
            height: 80px; 
            resize: vertical; 
        }
        .order-summary { 
            background: #f8f9fa; 
            padding: 20px; 
            border-radius: 8px; 
            margin: 20px 0; 
        }
        .order-item { 
            display: flex; 
            justify-content: space-between; 
            padding: 8px 0; 
            border-bottom: 1px solid #eee; 
        }
        .order-item:last-child { 
            border-bottom: none; 
        }
        .total { 
            font-size: 1.2em; 
            font-weight: bold; 
            color: #764ba2; 
            text-align: right; 
            margin-top: 15px; 
        }
        .submit-btn { 
            background: linear-gradient(90deg, #667eea 0%, #764ba2 100%); 
            color: #fff; 
            border: none; 
            border-radius: 25px; 
            padding: 12px 36px; 
            font-size: 1.1em; 
            font-weight: 600; 
            cursor: pointer; 
            width: 100%; 
            margin-top: 20px; 
        }
        .submit-btn:hover { 
            background: linear-gradient(90deg, #764ba2 0%, #667eea 100%); 
        }

        /* Header Styles */
        .navbar {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            padding: 1rem 2rem;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
            position: sticky;
            top: 0;
            z-index: 1000;
            border-bottom: 2px solid #667eea;
        }

        .navbar-container {
            display: flex;
            justify-content: space-between;
            align-items: center;
            max-width: 1200px;
            margin: 0 auto;
        }

        .logo img {
            height: 60px;
            filter: drop-shadow(0 2px 4px rgba(0,0,0,0.2));
        }

        .menu-list {
            display: flex;
            list-style: none;
            align-items: center;
            gap: 2rem;
        }

        .menu-list a {
            text-decoration: none;
            color: #333;
            font-weight: 500;
            padding: 0.5rem 1rem;
            border-radius: 25px;
            transition: all 0.3s ease;
            position: relative;
        }

        .menu-list a:hover {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            transform: translateY(-2px);
        }

        /* Dropdown Styles */
        .dropdown {
            position: relative;
        }

        .dropdown-content {
            display: none;
            position: absolute;
            top: 100%;
            left: 0;
            background: white;
            min-width: 160px;
            box-shadow: 0 8px 32px rgba(0,0,0,0.1);
            border-radius: 10px;
            overflow: hidden;
            z-index: 1000;
        }

        .dropdown:hover .dropdown-content {
            display: block;
        }

        .dropdown-content a {
            padding: 12px 16px;
            display: block;
            border-radius: 0;
        }

        /* Search Styles */
        .search {
            display: flex;
            align-items: center;
            background: white;
            border-radius: 25px;
            padding: 0.5rem;
            box-shadow: 0 4px 15px rgba(0,0,0,0.1);
        }

        .search input {
            border: none;
            padding: 0.5rem 1rem;
            border-radius: 20px;
            outline: none;
            width: 200px;
        }

        .search button {
            background: linear-gradient(45deg, #667eea, #764ba2);
            border: none;
            padding: 0.5rem;
            border-radius: 50%;
            cursor: pointer;
            transition: transform 0.3s ease;
        }

        .search button:hover {
            transform: scale(1.1);
        }

        /* Cart Styles */
        .cart {
            position: relative;
        }

        .cart a {
            display: flex;
            align-items: center;
            position: relative;
            padding: 0.5rem;
            border-radius: 50%;
            background: linear-gradient(45deg, #667eea, #764ba2);
            transition: transform 0.3s ease;
        }

        .cart a:hover {
            transform: scale(1.1);
        }

        .cart-icon {
            width: 24px;
            height: 24px;
            filter: brightness(0) invert(1);
        }

        .cart-count {
            position: absolute;
            top: -8px;
            right: -8px;
            background: #ff4757;
            color: white;
            border-radius: 50%;
            width: 20px;
            height: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
            font-weight: bold;
        }

        /* Footer */
        .footer {
            background: linear-gradient(135deg, #2c3e50 0%, #34495e 100%);
            color: white;
            padding: 3rem 0 1rem;
            margin-top: 4rem;
        }

        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 2rem;
        }

        .row {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 2rem;
        }

        .footer-col h4 {
            font-size: 1.3rem;
            margin-bottom: 1rem;
            color: #667eea;
            position: relative;
        }

        .footer-col h4::after {
            content: '';
            position: absolute;
            bottom: -5px;
            left: 0;
            width: 50px;
            height: 2px;
            background: #667eea;
        }

        .footer-col ul {
            list-style: none;
        }

        .footer-col ul li {
            margin-bottom: 0.8rem;
        }

        .footer-col ul li a {
            color: #bdc3c7;
            text-decoration: none;
            transition: color 0.3s ease;
        }

        .footer-col ul li a:hover {
            color: #667eea;
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .navbar {
                padding: 1rem;
            }

            .navbar-container {
                flex-direction: column;
                gap: 1rem;
            }

            .menu-list {
                flex-wrap: wrap;
                gap: 1rem;
            }

            .search input {
                width: 150px;
            }


        }
    </style>
</head>
<body>
    <%-- NAVBAR GIỐNG TRANGCHU --%>
    <header class="navbar">
        <div class="navbar-container">
            <!-- Hamburger menu for mobile (no JS) -->
            <input type="checkbox" id="hamburger-toggle" class="hamburger-toggle" hidden>
            <label for="hamburger-toggle" class="hamburger-icon">
                <span></span>
                <span></span>
                <span></span>
            </label>
            <div class="menu-overlay"></div>
            <div class="menu-wrapper">
                <nav class="menu">
                    <ul class="menu-list">
                        <c:choose>
                            <c:when test="${not empty sessionScope.loggedInUser}">
                                <li class="user-info-mobile">
                                    <i class="fas fa-user-circle"></i>
                                    <span>Chào, ${sessionScope.fullName != null && sessionScope.fullName != '' ? sessionScope.fullName : sessionScope.loggedInUser}!</span>
                                </li>
                            </c:when>
                        </c:choose>
                        <li class="search">
                            <input type="text" placeholder="Tìm kiếm sản phẩm...">
                            <button><i class="fas fa-search" style="color: white;"></i></button>
                        </li>
                        <li><a href="<%= request.getContextPath() %>/home">Trang Chủ</a></li>
                        <li><a href="<%= request.getContextPath() %>/gioithieu.jsp">Giới thiệu</a></li>
                        <li class="dropdown">
                            <a href="#" class="dropbtn" tabindex="0">Quần Áo <i class="fas fa-caret-down"></i></a>
                            <div class="dropdown-content">
                                <a href="<%= request.getContextPath() %>/aothun">Áo thun</a>
                                <a href="<%= request.getContextPath() %>/aokhoac">Áo Khoác</a>
                                <a href="<%= request.getContextPath() %>/quan">Quần</a>
                            </div>
                        </li>
                        <li><a href="<%= request.getContextPath() %>/user-orders">Đơn hàng của tôi</a></li>
                        <li class="cart-mobile">
                            <a href="cart.jsp" title="Giỏ hàng">
                                Giỏ hàng
                                <span class="cart-count">
                                    <c:choose>
                                        <c:when test="${not empty sessionScope.cart}">
                                            <c:set var="total" value="0"/>
                                            <c:forEach var="entry" items="${sessionScope.cart}">
                                                <c:set var="total" value="${total + entry.value}"/>
                                            </c:forEach>
                                            ${total}
                                        </c:when>
                                        <c:otherwise>0</c:otherwise>
                                    </c:choose>
                                </span>
                            </a>
                        </li>
                        <c:choose>
                            <c:when test="${not empty sessionScope.loggedInUser}">
                                <li style="margin-top:auto;"><a href="<%= request.getContextPath() %>/LogoutServlet">Đăng xuất</a></li>
                            </c:when>
                            <c:otherwise>
                                <li style="margin-top:auto;"><a href="<%= request.getContextPath() %>/taikhoan.jsp">Tài Khoản</a></li>
                                <li><a href="<%= request.getContextPath() %>/dangky.jsp">Đăng Ký</a></li>
                            </c:otherwise>
                        </c:choose>
                    </ul>
                </nav>
            </div>
            <div class="navbar-left"> 
                <div class="logo">
                    <a href="<%= request.getContextPath() %>/home">
                        <img src="<%= request.getContextPath() %>/thumb/logo.png" alt="Logo" style="height:60px;">
                    </a>
                </div>
            </div>
            <div class="navbar-center">
                <nav class="menu-desktop">
                    <ul class="menu-list">
                        <li><a href="<%= request.getContextPath() %>/home">Trang Chủ</a></li>
                        <li><a href="<%= request.getContextPath() %>/gioithieu.jsp">Giới thiệu</a></li>
                        <li class="dropdown">
                            <a href="#" class="dropbtn" tabindex="0">Quần Áo <i class="fas fa-caret-down"></i></a>
                            <div class="dropdown-content">
                                <a href="<%= request.getContextPath() %>/aothun">Áo thun</a>
                                <a href="<%= request.getContextPath() %>/aokhoac">Áo Khoác</a>
                                <a href="<%= request.getContextPath() %>/quan">Quần</a>
                            </div>
                        </li>
                        <li class="search">
                            <input type="text" placeholder="Tìm kiếm sản phẩm...">
                            <button><i class="fas fa-search" style="color: white;"></i></button>
                        </li>
                    </ul>
                </nav>
            </div>

            <div class="navbar-right">
                <ul class="menu-list auth-menu">
                    <li class="cart">
                        <a href="cart.jsp" title="Giỏ hàng">
                            <i class="fas fa-shopping-cart cart-icon"></i>
                            <span class="cart-count">
                                <%= session.getAttribute("cart") != null ? ((Map)session.getAttribute("cart")).values().stream().mapToInt(i -> (int)i).sum() : 0 %>
                            </span>
                        </a>
                    </li>
                    <%-- Đăng nhập/Đăng ký hoặc thông tin user --%>
                    <% if (session.getAttribute("loggedInUser") != null) { %>
                        <li class="user-info">
                            <i class="fas fa-user-circle"></i>
                            <span>Chào, <%= session.getAttribute("fullName") != null && !((String)session.getAttribute("fullName")).isEmpty() ? session.getAttribute("fullName") : session.getAttribute("loggedInUser") %>!</span>
                            <a href="<%= request.getContextPath() %>/LogoutServlet">Đăng xuất</a>
                        </li>
                    <% } else { %>
                        <li><a href="<%= request.getContextPath() %>/taikhoan.jsp">Tài Khoản</a></li>
                        <li><a href="<%= request.getContextPath() %>/dangky.jsp">Đăng Ký</a></li>
                    <% } %>
                </ul>
            </div>
        </div>
    </header>


    <div class="checkout-container">
        <h2><i class="fas fa-shipping-fast"></i> Thông tin giao hàng</h2>
        
        <%-- Hiển thị thông báo lỗi nếu có --%>
        <% if (request.getAttribute("message") != null) { %>
            <div style="background: #f8d7da; color: #721c24; padding: 10px; border-radius: 5px; margin-bottom: 20px;">
                <%= request.getAttribute("message") %>
            </div>
        <% } %>
        
        <form action="<%= request.getContextPath() %>/BuyNowServlet" method="post" id="checkoutForm">
            <div class="form-group">
                <label>Họ và tên:</label>
                <input type="text" name="customerName" required>
            </div>
            
            <div class="form-group">
                <label>Số điện thoại:</label>
                <input type="text" name="customerPhone" required>
            </div>
            
            <div class="form-group">
                <label>Địa chỉ giao hàng:</label>
                <input type="text" name="shippingAddress" required>
            </div>
            
            <div class="form-group">
                <label>Ghi chú:</label>
                <textarea name="notes" placeholder="Ghi chú thêm về đơn hàng (không bắt buộc)"></textarea>
            </div>
            
            <div class="order-summary">
                <h3><i class="fas fa-shopping-bag"></i> Đơn hàng của bạn</h3>
                <% for (Map.Entry<Product, Integer> entry : cartDetails.entrySet()) { 
                    Product p = entry.getKey(); 
                    int qty = entry.getValue(); 
                %>
                    <div class="order-item">
                        <span><%= p.getTenSanPham() %> x <%= qty %></span>
                        <span><%= nf.format(p.getGia() * qty) %>đ</span>
                    </div>
                <% } %>
                <div class="total">
                    Tổng tiền: <%= nf.format(total) %>đ
                </div>
            </div>
            
            <button type="submit" class="submit-btn">
                <i class="fas fa-credit-card"></i> Đặt hàng
            </button>
        </form>
    </div>
    <%-- FOOTER GIỐNG TRANGCHU --%>
    <div class="footer">
        <div class="container">
            <div class="row">
                <div class="footer-col">
                    <h4><i class="fas fa-question-circle"></i> TRỢ GIÚP</h4>
                    <ul>
                        <li><a href="#">Giới thiệu</a></li>
                        <li><a href="#">Chính sách đổi trả hàng</a></li>
                        <li><a href="#">Quy định thanh toán và bảo mật</a></li>
                        <li><a href="#">Chính sách bảo mật thông tin khách hàng</a></li>
                    </ul>
                </div>
                <div class="footer-col">
                    <h4><i class="fas fa-map-marker-alt"></i> ĐỊA CHỈ</h4>
                    <ul>
                        <li><a href="#">Website: WWW.SHOPTHOITRANG.COM</a></li>
                        <li><a href="#">CS1: 68 Nguyễn Chí Thanh</a></li>
                        <li><a href="#">CS2: Đang cập nhật...</a></li>
                    </ul>
                </div>
                <div class="footer-col">
                    <h4><i class="fas fa-phone"></i> THÔNG TIN LIÊN HỆ</h4>
                    <ul>
                        <li><a href="tel:09123abcxyz">📞 Hotline: 09123abcxyz</a></li>
                        <li><a href="mailto:quanggminhk@gmail.com">📧 Email: quanggminhk@gmail.com</a></li>
                    </ul>
                </div>
            </div>
        </div>
    </div>
    <script>
        function submitForm(event) {
            event.preventDefault();
            console.log('Form submission started...');
            
            var form = document.getElementById('checkoutForm');
            var formData = new FormData(form);
            
            // Log form data
            for (var pair of formData.entries()) {
                console.log(pair[0] + ': ' + pair[1]);
            }
            
            // Kiểm tra validation
            var customerName = formData.get('customerName');
            var customerPhone = formData.get('customerPhone');
            var shippingAddress = formData.get('shippingAddress');
            
            if (!customerName || !customerPhone || !shippingAddress) {
                alert('Vui lòng điền đầy đủ thông tin bắt buộc!');
                return;
            }
            
            console.log('Form validation passed, submitting...');
            // Submit form
            form.submit();
        }
        
        // Thêm event listener cho form
        document.addEventListener('DOMContentLoaded', function() {
            var form = document.getElementById('checkoutForm');
            form.addEventListener('submit', function(e) {
                console.log('Form submit event triggered');
            });
        });
         

   
    </script>
</body>
</html> 