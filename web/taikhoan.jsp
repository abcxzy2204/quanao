<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.LinkedHashMap" %>
<%@ page import="dal.ProductDAO" %>
<%@ page import="model.Product" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng Nhập - Shop Thời Trang Thể Thao</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
        /* CSS của bạn đã cung cấp */
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Arial', sans-serif;
            line-height: 1.6;
            color: #333;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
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
            flex-wrap: nowrap;
        }

        .logo img {
            height: 60px;
            filter: drop-shadow(0 2px 4px rgba(0,0,0,0.2));
        }

        .logo-text {
            font-size: 1.8rem;
            font-weight: bold;
            background: linear-gradient(45deg, #667eea, #764ba2);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .menu-list {
            display: flex;
            list-style: none;
            align-items: center;
            gap: 1rem;
            flex-wrap: nowrap;
            white-space: nowrap;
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

        .menu-list a.active {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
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

        /* Navbar Cart Container */
        .navbar-cart {
            display: flex;
            align-items: center;
            margin-left: 20px;
        }

        /* Cart Panel */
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

        /* Mobile cart panel */
        @media (max-width: 768px) {
            .cart-panel {
                position: fixed !important;
                top: 80px !important;
                right: 10px !important;
                left: 10px !important;
                min-width: auto !important;
                max-height: 60vh !important;
                z-index: 1100 !important;
                width: calc(100% - 20px) !important;
                margin: 0 auto !important;
                transform: translateX(100%) !important;
                transition: transform 0.3s ease !important;
                padding: 1rem !important;
            }
            
            .cart-panel:not(.hidden) {
                transform: translateX(0) !important;
            }
            
            .cart-panel.hidden {
                transform: translateX(100%) !important;
            }
            
            .cart-panel h3 {
                font-size: 1.2rem !important;
                margin-bottom: 0.8rem !important;
            }
            
            .cart-panel .close-cart-btn {
                padding: 0.6rem 1rem !important;
                font-size: 0.9rem !important;
            }
            
            .cart-panel .cart-items li {
                font-size: 0.8rem !important;
                padding: 0.4rem 0 !important;
            }
            
            .cart-panel .cart-total {
                font-size: 1rem !important;
                margin-bottom: 0.8rem !important;
            }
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

        /* User Info Styles */
        .user-info {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: nowrap;
            white-space: nowrap;
        }

        .user-info .fas {
            color: #667eea;
            font-size: 1.2em;
        }

        .user-info span {
            color: #333;
            font-weight: 500;
            margin-right: 10px;
        }

        .user-info a {
            color: #667eea;
            text-decoration: none;
            font-weight: 500;
            padding: 5px 10px;
            border-radius: 15px;
            transition: all 0.3s ease;
            font-size: 0.9em;
            white-space: nowrap;
        }

        .user-info a:hover {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            transform: translateY(-1px);
        }

        /* Responsive cho user-info */
        @media (max-width: 768px) {
            .user-info {
                flex-direction: row !important;
                gap: 10px !important;
                text-align: left !important;
                white-space: nowrap !important;
                align-items: center !important;
            }
            
            .user-info span {
                margin-right: 10px !important;
                margin-bottom: 0 !important;
            }
            .navbar-cart {
                margin-left: 10px !important;
            }
            .user-info a {
                margin-left: 10px !important;
            }
        }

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

        /* Hamburger icon styles */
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
        }
        .hamburger-icon span {
            display: block;
            width: 25px;
            height: 3px;
            margin: 3px 0;
            background: #667eea;
            border-radius: 2px;
            transition: 0.3s;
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
            }
            
            #hamburger-toggle:checked ~ .menu-wrapper {
                transform: translateX(0);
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

        /* Hide desktop cart on mobile */
        @media (max-width: 768px) {
            .cart-desktop {
                display: none !important;
            }
            
            /* Ẩn user-info-desktop trên mobile */
            .user-info-desktop {
                display: none !important;
            }
        }

        /* Main Content */
        .main-content {
            flex: 1;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 2rem;
        }

        .login-container {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(20px);
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.2);
            padding: 3rem;
            width: 100%;
            max-width: 450px;
            position: relative;
            overflow: hidden;
        }

        .login-container::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(45deg, #667eea, #764ba2);
        }

        .login-header {
            text-align: center;
            margin-bottom: 2rem;
        }

        .login-header h2 {
            font-size: 2.2rem;
            color: #333;
            margin-bottom: 0.5rem;
            background: linear-gradient(45deg, #667eea, #764ba2);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .login-header p {
            color: #666;
            font-size: 1rem;
        }

        .form-group {
            margin-bottom: 1.5rem;
            position: relative;
        }

        .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            color: #333;
            font-weight: 500;
            font-size: 0.95rem;
        }

        .input-wrapper {
            position: relative;
        }

        .form-group input {
            width: 100%;
            padding: 1rem 1rem 1rem 3rem;
            border: 2px solid #e1e8ed;
            border-radius: 15px;
            font-size: 1rem;
            transition: all 0.3s ease;
            background: white;
            outline: none;
        }

        .form-group input:focus {
            border-color: #667eea;
            box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
            transform: translateY(-2px);
        }

        .input-icon {
            position: absolute;
            left: 1rem;
            top: 50%;
            transform: translateY(-50%);
            color: #999;
            font-size: 1.1rem;
            transition: color 0.3s ease;
        }

        .form-group input:focus + .input-icon {
            color: #667eea;
        }

        .password-toggle {
            position: absolute;
            right: 1rem;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: none;
            color: #999;
            cursor: pointer;
            font-size: 1.1rem;
            transition: color 0.3s ease;
        }

        .password-toggle:hover {
            color: #667eea;
        }

        .form-options {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            font-size: 0.9rem;
        }

        .remember-me {
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .remember-me input[type="checkbox"] {
            width: auto;
            margin: 0;
        }

        .forgot-password {
            color: #667eea;
            text-decoration: none;
            transition: color 0.3s ease;
        }

        .forgot-password:hover {
            color: #764ba2;
            text-decoration: underline;
        }

        .login-btn {
            width: 100%;
            padding: 1rem;
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            border: none;
            border-radius: 15px;
            font-size: 1.1rem;
            font-weight: bold;
            cursor: pointer;
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }

        .login-btn:hover {
            transform: translateY(-3px);
            box-shadow: 0 10px 30px rgba(102, 126, 234, 0.4);
        }

        .login-btn:active {
            transform: translateY(-1px);
        }

        .login-btn.loading {
            pointer-events: none;
            opacity: 0.8;
        }

        .login-btn.loading::after {
            content: '';
            position: absolute;
            top: 50%;
            left: 50%;
            width: 20px;
            height: 20px;
            margin: -10px 0 0 -10px;
            border: 2px solid transparent;
            border-top: 2px solid white;
            border-radius: 50%;
            animation: spin 1s linear infinite;
        }

        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        .divider {
            margin: 2rem 0;
            text-align: center;
            position: relative;
            color: #999;
        }

        .divider::before {
            content: '';
            position: absolute;
            top: 50%;
            left: 0;
            right: 0;
            height: 1px;
            background: #e1e8ed;
        }

        .divider span {
            background: rgba(255, 255, 255, 0.95);
            padding: 0 1rem;
        }

        .social-login {
            display: flex;
            gap: 1rem;
            margin-bottom: 2rem;
        }

        .social-btn {
            flex: 1;
            padding: 0.8rem;
            border: 2px solid #e1e8ed;
            border-radius: 12px;
            background: white;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0.5rem;
            font-weight: 500;
        }

        .social-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.1);
        }

        .social-btn.google {
            color: #db4437;
        }

        .social-btn.facebook {
            color: #4267B2;
        }

        .register-link {
            text-align: center;
            margin-top: 1.5rem;
            color: #666;
        }

        .register-link a {
            color: #667eea;
            text-decoration: none;
            font-weight: 600;
            transition: color 0.3s ease;
        }

        .register-link a:hover {
            color: #764ba2;
            text-decoration: underline;
        }

        /* Error/Success Messages */
        .message {
            padding: 1rem;
            border-radius: 10px;
            margin-bottom: 1rem;
            display: block; /* Mặc định hiển thị nếu có lỗi từ server */
            text-align: center;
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

            .login-container {
                margin: 1rem;
                padding: 2rem;
            }

            .login-header h2 {
                font-size: 1.8rem;
            }

            .social-login {
                flex-direction: column;
            }
        }

        @media (max-width: 480px) {
            .main-content {
                padding: 1rem;
            }

            .login-container {
                padding: 1.5rem;
            }
        }
    </style>
</head>
<body>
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
                            <a href="javascript:void(0);" title="Giỏ hàng" onclick="toggleMobileCart()">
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

            <div class="navbar-right"> <%-- THÊM MỚI: Container bên phải cho User Info / Auth links --%>
                <ul class="menu-list auth-menu"> <%-- Dùng lại menu-list và thêm class auth-menu --%>
                    <%-- LOGIC HIỂN THỊ THÔNG TIN TÀI KHOẢN HOẶC ĐĂNG NHẬP/ĐĂNG KÝ --%>
                    <c:choose>
                        <c:when test="${not empty sessionScope.loggedInUser}">
                            <li class="user-info user-info-desktop">
                                <i class="fas fa-user-circle"></i>
                                <span>Chào, ${sessionScope.fullName != null && sessionScope.fullName != '' ? sessionScope.fullName : sessionScope.loggedInUser}!</span>
                                <a href="<%= request.getContextPath() %>/user-orders">
                                    <i class="fas fa-shopping-bag"></i> Đơn hàng của tôi
                                </a>
                                <a href="<%= request.getContextPath() %>/LogoutServlet">Đăng xuất</a>
                            </li>
                        </c:when>
                        <c:otherwise>
                            <li class="user-info-desktop"><a href="<%= request.getContextPath() %>/taikhoan.jsp">Tài Khoản</a></li>
                            <li class="user-info-desktop"><a href="<%= request.getContextPath() %>/dangky.jsp">Đăng Ký</a></li>
                        </c:otherwise>
                    </c:choose>
                </ul>
            </div>

            <div class="navbar-cart cart-desktop"> <%-- Container riêng cho cart --%>
                <div class="cart">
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
                </div>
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
                </form>
            </c:when>
            <c:otherwise>
                <div style="text-align:center;color:#888;margin:24px 0;">Giỏ hàng của bạn đang trống.</div>
            </c:otherwise>
        </c:choose>
    </div>

    <main class="main-content">
        <div class="login-container">
            <div class="login-header">
                <h2><i class="fas fa-user-circle"></i> Đăng Nhập</h2>
                <p>Chào mừng bạn quay trở lại!</p>
            </div>

            <%
                String error = (String) request.getAttribute("error");
                String success = (String) request.getAttribute("success");
                if (error != null) {
            %>
                    <div id="message" class="message error"><%= error %></div>
            <%
                } else if (success != null) {
            %>
                    <div id="message" class="message success"><%= success %></div>
            <%
                } else {
            %>
                    <div id="message" class="message" style="display: none;"></div>
            <%
                }
            %>

            <form action="<%= request.getContextPath() %>/LoginServlet" method="post">
                <div class="form-group">
                    <label for="username">Tên đăng nhập hoặc Email</label>
                    <div class="input-wrapper">
                        <input type="text" id="username" name="username" required value="<%= request.getParameter("username") != null ? request.getParameter("username") : "" %>">
                        <i class="fas fa-user input-icon"></i>
                    </div>
                </div>

                <div class="form-group">
                    <label for="password">Mật khẩu</label>
                    <div class="input-wrapper">
                        <input type="password" id="password" name="password" required>
                        <i class="fas fa-lock input-icon"></i>
                        <button type="button" class="password-toggle" onclick="togglePassword()">
                            <i class="fas fa-eye" id="passwordIcon"></i>
                        </button>
                    </div>
                </div>

                <div class="form-options">
                    <label class="remember-me">
                        <input type="checkbox" id="remember" name="remember">
                        <span>Ghi nhớ tôi</span>
                    </label>
                    <a href="#" class="forgot-password">Quên mật khẩu?</a>
                </div>

                <button type="submit" class="login-btn" id="loginBtn">
                    <i class="fas fa-sign-in-alt"></i> Đăng Nhập
                </button>
            </form>

            <div class="divider">
                <span>Hoặc đăng nhập với</span>
            </div>

            <div class="social-login">
                <button class="social-btn google" onclick="loginWithGoogle()">
                    <i class="fab fa-google"></i>
                    Google
                </button>
                <button class="social-btn facebook" onclick="loginWithFacebook()">
                    <i class="fab fa-facebook-f"></i>
                    Facebook
                </button>
            </div>

            <div class="register-link">
                Chưa có tài khoản? <a href="<%= request.getContextPath() %>/dangky.jsp">Đăng ký ngay</a>
            </div>
        </div>
    </main>

    <script>
        // Password visibility toggle
        function togglePassword() {
            const passwordInput = document.getElementById('password');
            const passwordIcon = document.getElementById('passwordIcon');
            
            if (passwordInput.type === 'password') {
                passwordInput.type = 'text';
                passwordIcon.className = 'fas fa-eye-slash';
            } else {
                passwordInput.type = 'password';
                passwordIcon.className = 'fas fa-eye';
            }
        }

        // Show message function (đã chỉnh sửa để lấy từ JSP)
        function showMessage(text, type) {
            const messageEl = document.getElementById('message');
            messageEl.textContent = text;
            messageEl.className = `message ${type}`;
            messageEl.style.display = 'block';
            
            setTimeout(() => {
                messageEl.style.display = 'none';
            }, 5000);
        }
        
        // Cần gọi showMessage nếu có thông báo từ server sau khi load trang
        window.addEventListener('load', function() {
            const messageEl = document.getElementById('message');
            if (messageEl && messageEl.textContent.trim() !== '') {
                messageEl.style.display = 'block';
                setTimeout(() => {
                    messageEl.style.display = 'none';
                }, 5000);
            }

            const loginContainer = document.querySelector('.login-container');
            loginContainer.style.opacity = '0';
            loginContainer.style.transform = 'translateY(30px)';
            
            setTimeout(() => {
                loginContainer.style.transition = 'all 0.6s ease';
                loginContainer.style.opacity = '1';
                loginContainer.style.transform = 'translateY(0)';
            }, 200);
        });

        // Social login functions (demo)
        function loginWithGoogle() {
            showMessage('Chức năng đăng nhập Google đang được phát triển...', 'error');
        }
        
        function loginWithFacebook() {
            showMessage('Chức năng đăng nhập Facebook đang được phát triển...', 'error');
        }
        
        // Input animations
        const inputs = document.querySelectorAll('input[type="text"], input[type="password"]');
        inputs.forEach(input => {
            input.addEventListener('focus', function() {
                this.parentElement.classList.add('focused');
            });
            
            input.addEventListener('blur', function() {
                this.parentElement.classList.remove('focused');
            });
        });

        // Add floating label effect
        inputs.forEach(input => {
            input.addEventListener('input', function() {
                const icon = this.nextElementSibling;
                if (this.value.length > 0) {
                    icon.style.color = '#667eea';
                } else {
                    icon.style.color = '#999';
                }
            });
        });

        // Smooth scrolling for anchor links
        document.querySelectorAll('a[href^="#"]').forEach(anchor => {
            anchor.addEventListener('click', function (e) {
                e.preventDefault();
                const target = document.querySelector(this.getAttribute('href'));
                if (target) {
                    target.scrollIntoView({
                        behavior: 'smooth'
                    });
                }
            });
        });

        function toggleCartPanel() {
            var panel = document.getElementById('cart-panel');
            if (panel.classList.contains('hidden')) {
                panel.classList.remove('hidden');
            } else {
                panel.classList.add('hidden');
            }
        }

        function toggleMobileCart() {
            // Đóng hamburger menu trước
            var hamburgerToggle = document.getElementById('hamburger-toggle');
            if (hamburgerToggle.checked) {
                hamburgerToggle.checked = false;
            }
            
            // Sau đó mở cart panel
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