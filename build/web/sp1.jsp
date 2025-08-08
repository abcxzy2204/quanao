<%@page import="java.util.LinkedHashMap"%>
<%@page import="model.Product"%>
<%@page import="dal.ProductDAO"%>
<%@page import="java.util.Map"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

   <%@ taglib prefix="c" uri="jakarta.tags.core" %>
   <%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<head>
    <title>Chi tiết sản phẩm</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
        body {
            font-family: 'Segoe UI', Arial, sans-serif;
            background: #f7f7f7;
            margin: 0;
            padding: 0;
        }
        /* ===== MENU (NAVBAR) ===== */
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
        /* ===== FOOTER ===== */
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

        @media (max-width: 900px) {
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
            .footer {
                padding: 2rem 0 1rem;
            }
        }
        .cart-panel {
            position: fixed;
            top: 100px;
            right: 20px;
            background: white;
            border-radius: 15px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.2);
            padding: 1.5rem;
            min-width: 300px;
            max-height: 400px;
            overflow-y: auto;
            z-index: 1000;
            transform: translateX(100%);
            transition: transform 0.3s ease;
        }

        .cart-panel:not(.hidden) {
            transform: translateX(0);
        }

        .cart-panel.hidden {
            transform: translateX(100%);
        }

        .cart-panel h3 {
            color: #333;
            margin-bottom: 1rem;
            font-size: 1.5rem;
        }

        .cart-items {
            list-style: none;
            margin-bottom: 1rem;
        }

        .cart-items li {
            padding: 0.5rem 0;
            border-bottom: 1px solid #eee;
            font-size: 0.9rem;
        }

        .cart-total {
            font-weight: bold;
            font-size: 1.2rem;
            color: #667eea;
            margin-bottom: 1rem;
        }

        .close-cart-btn {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            border: none;
            padding: 0.8rem 1.5rem;
            border-radius: 25px;
            cursor: pointer;
            width: 100%;
            font-weight: bold;
            transition: transform 0.3s ease;
        }

        .close-cart-btn:hover {
            transform: translateY(-2px);
        }

        /* Giữ lại các style củ cho chi tiết sản phẩm */
        #wrapper {
            max-width: 1100px;
            margin: 40px auto;
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 4px 24px rgba(0,0,0,0.08);
            padding: 32px 32px 40px 32px;
        }

        /* Responsive cho wrapper */
        @media (max-width: 768px) {
            #wrapper {
                margin: 10px 5px;
                padding: 15px 10px 25px 10px;
                border-radius: 8px;
            }
            
            .content h3 {
                font-size: 1.6em;
                margin-bottom: 15px;
                text-align: center;
            }
            
            .flex-box {
                flex-direction: column;
                gap: 15px;
            }
            
            .left, .right {
                flex: none;
                padding: 0;
                width: 100%;
            }
            
            .big-img {
                margin-bottom: 10px;
                text-align: center;
            }
            
            .big-img img {
                height: auto;
                max-width: 100%;
                width: 100%;
                max-height: 300px;
                object-fit: contain;
                display: block;
                margin: 0 auto;
            }
            
            .image img {
                width: 60px;
                height: 60px;
            }
            
            .name {
                font-size: 1.4em;
                text-align: center;
            }
            
            .price {
                font-size: 1.3em;
                text-align: center;
            }
            
            .cart-btn, .buy-btn {
                width: 100%;
                margin-bottom: 10px;
                margin-right: 0;
                padding: 12px 20px;
            }
            
            /* Đảm bảo tất cả hình ảnh responsive */
            img {
                max-width: 100%;
                height: auto;
            }
            
            /* Layout mobile tối ưu */
            .quantity {
                justify-content: center;
                margin-bottom: 15px;
            }
            
            .cart-btn, .buy-btn {
                margin-bottom: 8px;
            }
            
            /* Đảm bảo không có overflow */
            body {
                overflow-x: hidden;
            }
            
            #wrapper {
                overflow: hidden;
            }
        }

        @media (max-width: 480px) {
            #wrapper {
                margin: 5px 2px;
                padding: 10px 8px 20px 8px;
            }
            
            .content h3 {
                font-size: 1.4em;
                margin-bottom: 10px;
            }
            
            .big-img img {
                height: auto;
                width: 100%;
                max-width: 100%;
                max-height: 250px;
                object-fit: contain;
                display: block;
                margin: 0 auto;
            }
            
            .name {
                font-size: 1.3em;
                text-align: center;
            }
            
            .price {
                font-size: 1.1em;
                text-align: center;
            }
            
            /* Đảm bảo tất cả hình ảnh responsive */
            img {
                max-width: 100%;
                height: auto;
            }
        }
        .content h3 {
            text-align: center;
            font-size: 2.1em;
            color: #2d3436;
            margin-bottom: 32px;
            letter-spacing: 1px;
        }
        .flex-box {
            display: flex;
            gap: 40px;
        }
        .left {
            flex: 1.1;
        }
        .right {
            flex: 1.2;
            padding: 0 10px;
        }
        .big-img {
            margin-bottom: 18px;
        }
        .big-img .url {
            font-size: 0.98em;
            color: #636e72;
            margin-bottom: 10px;
        }
        .big-img img {
            width: 100%;
            max-width: 490px;
            height: auto;
            max-height: 450px;
            object-fit: contain;
            border-radius: 10px;
            border: 1.5px solid #dfe6e9;
            box-shadow: 0 2px 8px rgba(0,0,0,0.04);
        }
        .image img {
            width: 80px;
            height: 80px;
            object-fit: cover;
            border-radius: 8px;
            border: 1px solid #b2bec3;
            margin-top: 10px;
            cursor: pointer;
            transition: box-shadow 0.2s;
        }
        .image img:hover {
            box-shadow: 0 0 0 2px #0984e3;
        }
        .name {
            font-size: 2.1em;
            font-weight: 700;
            color: #222f3e;
            margin-bottom: 12px;
        }
        .price {
            color: #e74c3c;
            font-size: 1.7em;
            font-weight: 600;
            margin-bottom: 18px;
        }
        .quantity {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 18px;
        }
        .quantity p {
            margin: 0;
            font-weight: 500;
        }
        .so {
            width: 60px;
            padding: 6px 8px;
            font-size: 1em;
            border: 1px solid #b2bec3;
            border-radius: 5px;
            outline: none;
        }
        .cart-btn, .buy-btn {
            padding: 10px 22px;
            margin-right: 10px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 1em;
            font-weight: 500;
            transition: background 0.2s, color 0.2s;
        }
        .cart-btn {
            background: #0984e3;
            color: #fff;
        }
        .cart-btn:hover {
            background: #74b9ff;
            color: #222f3e;
        }
        .buy-btn {
            background: #00b894;
            color: #fff;
        }
        .buy-btn:hover {
            background: #55efc4;
            color: #222f3e;
        }
        .message {
            margin: 10px 0 18px 0;
            padding: 10px 18px;
            border-radius: 5px;
            font-size: 1em;
        }
        .message.error {
            background: #ffeaea;
            color: #d63031;
            border: 1px solid #fab1a0;
        }
        .message.success {
            background: #eafaf1;
            color: #00b894;
            border: 1px solid #81ecec;
        }
        .gh .d {
            background: #f1f2f6;
            border-radius: 7px;
            padding: 12px 18px;
            margin-bottom: 18px;
            color: #636e72;
            font-size: 1em;
        }
        .msp .g {
            background: #dfe6e9;
            border-radius: 7px;
            padding: 8px 16px;
            margin-bottom: 18px;
            color: #636e72;
            font-size: 1em;
        }
        .product-info-section {
            background: #f8f9fa;
            border-radius: 7px;
            padding: 18px 20px;
            margin-top: 18px;
        }
        .product-info-section h4 {
            margin-top: 0;
            color: #222f3e;
            font-size: 1.2em;
            font-weight: 600;
        }
        .product-description {
            color: #636e72;
            margin-bottom: 8px;
        }
        .product-type {
            color: #636e72;
        }
        @media (max-width: 900px) {
            .flex-box {
                flex-direction: column;
            }
            .left, .right {
                padding: 0;
            }
            #wrapper {
                padding: 12px 4vw 24px 4vw;
            }
        }
    </style>
</head>
<body>
<!-- Navbar/menu giống trangchu.jsp -->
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
                        <form action="<%= request.getContextPath() %>/search" method="GET" style="display: flex; align-items: center; gap: 10px;">
                            <input type="text" name="q" placeholder="Tìm kiếm sản phẩm..." required>
                            <button type="submit"><i class="fas fa-search" style="color: white;"></i></button>
                        </form>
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
                        <a href="javascript:void(0);" title="Giỏ hàng" onclick="toggleCartPanel()">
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
        <div class="navbar-left"> <%-- THÊM MỚI: Container bên trái cho Logo --%>
            <div class="logo">
                <a href="<%= request.getContextPath() %>/home">
                    <img src="<%= request.getContextPath() %>/thumb/logo.png" alt="Logo" style="height:60px;">
                    
                </a>
            </div>
        </div>

        <div class="navbar-center"> <%-- THÊM MỚI: Container giữa cho Menu chính --%>
            <nav class="menu">
                <ul class="menu-list">
                    <li><a href="<%= request.getContextPath() %>/home">Trang Chủ</a></li>
                    <li><a href="<%= request.getContextPath() %>/gioithieu.jsp">Giới thiệu</a></li>
                    
                    <%-- Dropdown menu (Nếu bạn có) --%>
                    <li class="dropdown">
                        <a href="#" class="dropbtn">Quần Áo <i class="fas fa-caret-down"></i></a>
                        <div class="dropdown-content">
                            <a href="<%= request.getContextPath() %>/aothun">Áo thun</a>
                            <a href="<%= request.getContextPath() %>/aokhoac">Áo Khoác</a>
                            <a href="<%= request.getContextPath() %>/quan">Quần</a>
                        </div>
                    </li>
                    <li class="search">
                        <form action="<%= request.getContextPath() %>/search" method="GET" style="display: flex; align-items: center; gap: 10px;">
                            <input type="text" name="q" placeholder="Tìm kiếm sản phẩm..." required>
                            <button type="submit"><i class="fas fa-search" style="color: white;"></i></button>
                        </form>
                    </li>
                </ul>
            </nav>
        </div>

        <div class="navbar-right"> <%-- THÊM MỚI: Container bên phải cho User Info / Auth links --%>
            <ul class="menu-list auth-menu"> <%-- Dùng lại menu-list và thêm class auth-menu --%>
                <li class="cart">
                    <a href="javascript:void(0);" title="Giỏ hàng" onclick="toggleCartPanel()">
                        <i class="fas fa-shopping-cart cart-icon"></i>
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
                <%-- LOGIC HIỂN THỊ THÔNG TIN TÀI KHOẢN HOẶC ĐĂNG NHẬP/ĐĂNG KÝ --%>
                <c:choose>
                    <c:when test="${not empty sessionScope.loggedInUser}">
                        <li class="user-info">
                            <i class="fas fa-user-circle"></i>
                            <span>Chào, ${sessionScope.fullName != null && sessionScope.fullName != '' ? sessionScope.fullName : sessionScope.loggedInUser}!</span>
                            <a href="<%= request.getContextPath() %>/LogoutServlet">Đăng xuất</a>
                        </li>
                    </c:when>
                    <c:otherwise>
                        <li><a href="<%= request.getContextPath() %>/taikhoan.jsp">Tài Khoản</a></li>
                        <li><a href="<%= request.getContextPath() %>/dangky.jsp">Đăng Ký</a></li>
                    </c:otherwise>
                </c:choose>
            </ul>
        </div>
    </div>
</header>

<div id="cart-panel" class="cart-panel hidden">
        <h3><i class="fas fa-shopping-cart"></i> Giỏ hàng</h3>
        <button class="close-cart-btn" onclick="toggleCartPanel()">Đóng</button>
        <c:choose>
            <c:when test="${not empty sessionScope.cart}">
                <ul class="cart-items">
                    <% Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
                       ProductDAO productDAO = new ProductDAO();
                       double totalAmount = 0;
                       Map<Product, Integer> cartDetails = new LinkedHashMap<>();
                       if (cart != null) {
                         for (Map.Entry<Integer, Integer> entry : cart.entrySet()) {
                           Product p = productDAO.getProductById(entry.getKey());
                           if (p != null) {
                             cartDetails.put(p, entry.getValue());
                             totalAmount += p.getGia() * entry.getValue();
                           }
                         }
                       }
                    %>
                    <% for (Map.Entry<Product, Integer> entry : cartDetails.entrySet()) { Product p = entry.getKey(); int qty = entry.getValue(); %>
                    <li style="display:flex;align-items:center;justify-content:space-between;gap:8px;">
                        <span style="font-weight:500;flex:1;"> <%= p.getTenSanPham() %> </span>
                        <span style="color:#764ba2;">x<%= qty %></span>
                        <span style="margin-left:8px;white-space:nowrap;"> <fmt:formatNumber value="<%= p.getGia() * qty %>" type="currency" currencySymbol="đ"/></span>
                        <form action="cart" method="post" style="display:inline;margin-left:8px;">
                            <input type="hidden" name="productId" value="<%= p.getId() %>">
                            <input type="hidden" name="remove" value="1">
                            <button type="submit" style="background:none;border:none;color:#ff4757;font-size:1.2em;cursor:pointer;" title="Xóa"><i class="fas fa-times"></i></button>
                        </form>
                    </li>
                    <% } %>
                </ul>
                <div class="cart-total">Tổng: <fmt:formatNumber value="<%= totalAmount %>" type="currency" currencySymbol="đ"/></div>
<form action="BuyNowServlet" method="post" style="width:100%;display:block;text-align:center;margin-top:12px;">
                    <button type="submit" class="checkout-btn" style="width:100%;">Xem chi tiết & Thanh toán</button>
                </form>            </c:when>
            <c:otherwise>
                <div style="text-align:center;color:#888;margin:24px 0;">Giỏ hàng của bạn đang trống.</div>
            </c:otherwise>
        </c:choose>
    </div>

<div id="wrapper">
    <div class="content">
        <h3>Chi tiết sản phẩm</h3>
    </div>
    <c:choose>
        <c:when test="${not empty productDetail}">
            <div class="flex-box">
                <div class="left">
                    <div class="big-img">
                        <div class="url">Trang chủ &gt; ${productDetail.loaiSanPham} &gt; ${productDetail.tenSanPham}</div>
                        <img src="${productDetail.imageUrl}" alt="${productDetail.tenSanPham}" style="width: 490px; height: 450px;">
                    </div>
                    <div class="image">
                        <img id="ig" src="${productDetail.imageUrl}" alt="${productDetail.tenSanPham}" onclick="showImg(this.src)">
                    </div>
                </div>  
                <div class="right">
                    <div class="name">${productDetail.tenSanPham}</div>
                    <div class="price">
                        <fmt:formatNumber value="${productDetail.gia}" type="currency" currencySymbol="" maxFractionDigits="0" />VNĐ
                    </div>
                    <form action="cart" method="post" id="addToCartForm">
                        <input type="hidden" name="productId" value="${productDetail.id}">
                        <div class="quantity"> 
                            <p>Số lượng:</p>
                            <c:choose>
                                <c:when test="${productDetail.soluongtonkho > 0}">
                                    <input class="so" type="number" name="quantity" min="1" max="${productDetail.soluongtonkho}" value="1">
                                    <div class="stock-info" style="margin-top: 5px; color: #888; font-size: 0.95em;">
                                        Còn lại: <strong>${productDetail.soluongtonkho}</strong> sản phẩm
                                    </div>
                                    <button type="submit" class="cart-btn" title="Thêm vào giỏ hàng"><i class="fas fa-cart-plus"></i></button>
                                    <button type="submit" formaction="<%= request.getContextPath() %>/BuyNowServlet" class="buy-btn"> Mua ngay</button>
                                </c:when>
                                <c:otherwise>
                                    <div class="stock-info" style="margin-top: 5px; color: #dc3545; font-weight: bold; font-size: 1.05em;">
                                        Đã hết hàng
                                    </div>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </form>
                    <c:if test="${not empty errorMessage}">
                        <div class="message error">${errorMessage}</div>
                    </c:if>
                    <c:if test="${not empty successMessage}">
                        <div class="message success">${successMessage}</div>
                    </c:if>
                    <div class="gh">
                        <div class="d">
                            <p>Giao hàng toàn quốc, nhận hàng từ 2 sản phẩm</p>
                            <p>COD nội thành HN, HCM</p>
                            <p>Đổi trả trong 24h</p>
                        </div>
                    </div>
                    <div class="msp">
                        <div class="g"> <p>Mã Sản Phẩm: <c:out value="${productDetail.id}"/></p> </div>
                    </div>
                    <div class="product-info-section">
                        <h4>Mô tả sản phẩm</h4>
                        <p class="product-description">${productDetail.moTa}</p>
                        <p class="product-type"><strong>Loại sản phẩm:</strong> ${productDetail.loaiSanPham}</p>
                    </div>
                </div>      
            </div>
        </c:when>
        <c:otherwise>
            <div style="text-align: center; padding: 50px;">
                <h2>Không tìm thấy sản phẩm này hoặc ID không hợp lệ.</h2>
                <p>Vui lòng kiểm tra lại đường dẫn hoặc quay lại <a href="home">trang chủ</a>.</p>
            </div>
        </c:otherwise>
    </c:choose>
</div>
<script>
    function showImg(src) {
        document.querySelector('.big-img img').src = src;
    }
    // Nếu bạn có hàm addToCart() hiện tại, hãy giữ lại nó
    function addToCart() {
        // Logic thêm vào giỏ hàng bằng AJAX hoặc cách khác
        alert('Sản phẩm đã được thêm vào giỏ hàng (chức năng này cần được phát triển thêm)!');
    }
</script>
<!-- Footer giống trangchu.jsp -->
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
    function toggleCartPanel() {
        var panel = document.getElementById('cart-panel');
        if (panel.classList.contains('hidden')) {
            panel.classList.remove('hidden');
        } else {
            panel.classList.add('hidden');
        }
    }
    </script>
</body>
</html>
