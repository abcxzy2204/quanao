<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Product" %>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kết quả tìm kiếm - ${searchQuery}</title>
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
        }

        .navbar {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            box-shadow: 0 2px 20px rgba(0,0,0,0.1);
            position: sticky;
            top: 0;
            z-index: 1000;
        }

        .navbar-container {
            max-width: 1200px;
            margin: 0 auto;
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0 20px;
            position: relative;
        }

        .hamburger-toggle {
            display: none;
        }

        .hamburger-icon {
            display: none;
            flex-direction: column;
            cursor: pointer;
            padding: 10px;
            z-index: 1001;
        }

        .hamburger-icon span {
            width: 25px;
            height: 3px;
            background: #333;
            margin: 3px 0;
            transition: 0.3s;
        }

        .menu-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.5);
            z-index: 999;
        }

        .menu-wrapper {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 280px;
            height: 100vh;
            background: white;
            z-index: 1000;
            overflow-y: auto;
            transform: translateX(-100%);
            transition: transform 0.3s ease;
        }

        .menu {
            padding: 20px;
        }

        .menu-list {
            list-style: none;
            display: flex;
            flex-direction: column;
            gap: 15px;
        }

        .menu-list a {
            text-decoration: none;
            color: #333;
            font-weight: 500;
            transition: color 0.3s;
            display: block;
            padding: 10px 0;
        }

        .menu-list a:hover {
            color: #667eea;
        }

        .logo img {
            height: 60px;
        }

        .navbar-left {
            display: flex;
            align-items: center;
        }

        .navbar-center {
            display: flex;
            align-items: center;
        }

        .navbar-right {
            display: flex;
            align-items: center;
        }

        .menu-desktop {
            display: flex;
        }

        .menu-desktop .menu-list {
            display: flex;
            flex-direction: row;
            gap: 30px;
            align-items: center;
        }

        .dropdown {
            position: relative;
        }

        .dropbtn {
            background: none;
            border: none;
            cursor: pointer;
            font-size: inherit;
            font-family: inherit;
            color: inherit;
            text-decoration: none;
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .dropdown-content {
            display: none;
            position: absolute;
            background: white;
            min-width: 160px;
            box-shadow: 0 8px 16px rgba(0,0,0,0.2);
            z-index: 1;
            border-radius: 8px;
            overflow: hidden;
        }

        .dropdown-content a {
            color: #333;
            padding: 12px 16px;
            text-decoration: none;
            display: block;
            transition: background 0.3s;
        }

        .dropdown-content a:hover {
            background: #f5f5f5;
        }

        .dropdown:hover .dropdown-content {
            display: block;
        }

        .search {
            display: flex;
            align-items: center;
            background: #f5f5f5;
            border-radius: 25px;
            padding: 8px 15px;
            gap: 10px;
        }

        .search input {
            border: none;
            background: transparent;
            outline: none;
            width: 200px;
            font-size: 14px;
        }

        .search button {
            background: linear-gradient(45deg, #667eea, #764ba2);
            border: none;
            border-radius: 50%;
            width: 35px;
            height: 35px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: transform 0.2s;
        }

        .search button:hover {
            transform: scale(1.1);
        }

        .user-info {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: nowrap;
        }

        .user-info a {
            text-decoration: none;
            color: #333;
            font-size: 14px;
        }

        .auth-menu {
            display: flex;
            align-items: center;
            gap: 15px;
            flex-wrap: nowrap;
            list-style: none;
            margin: 0;
            padding: 0;
        }

        .user-info-desktop {
            display: flex;
            align-items: center;
            gap: 15px;
            flex-wrap: nowrap;
        }

        .navbar-right .menu-list {
            display: flex;
            align-items: center;
            gap: 15px;
            flex-wrap: nowrap;
            list-style: none;
            margin: 0;
            padding: 0;
            flex-direction: row;
        }

        .navbar-right .menu-list li {
            display: flex;
            align-items: center;
            white-space: nowrap;
        }

        .user-info-desktop {
            display: inline-flex;
            align-items: center;
            white-space: nowrap;
        }

        .cart {
            position: relative;
        }

        .cart-icon {
            font-size: 1.5rem;
            color: #333;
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

        .main-content {
            max-width: 1200px;
            margin: 40px auto;
            padding: 0 20px;
        }

        .search-header {
            background: white;
            border-radius: 15px;
            padding: 30px;
            margin-bottom: 30px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
            text-align: center;
        }

        .search-header h1 {
            color: #333;
            margin-bottom: 10px;
            font-size: 2rem;
        }

        .search-header p {
            color: #666;
            font-size: 1.1rem;
        }

        .search-form {
            margin: 20px 0;
            display: flex;
            justify-content: center;
            gap: 10px;
        }

        .search-form input {
            padding: 12px 20px;
            border: 2px solid #e0e0e0;
            border-radius: 25px;
            width: 300px;
            font-size: 16px;
            outline: none;
            transition: border-color 0.3s;
        }

        .search-form input:focus {
            border-color: #667eea;
        }

        .search-form button {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            border: none;
            border-radius: 25px;
            padding: 12px 25px;
            font-size: 16px;
            cursor: pointer;
            transition: transform 0.2s;
        }

        .search-form button:hover {
            transform: translateY(-2px);
        }

        .results-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
            gap: 25px;
            margin-top: 30px;
        }

        .product-card {
            background: white;
            border-radius: 15px;
            overflow: hidden;
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
            transition: transform 0.3s, box-shadow 0.3s;
            cursor: pointer;
        }

        .product-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 30px rgba(0,0,0,0.15);
        }

        .product-image {
            width: 100%;
            height: 250px;
            object-fit: cover;
        }

        .product-info {
            padding: 20px;
        }

        .product-name {
            font-size: 1.2rem;
            font-weight: 600;
            color: #333;
            margin-bottom: 10px;
            line-height: 1.4;
        }

        .product-price {
            font-size: 1.3rem;
            font-weight: 700;
            color: #667eea;
            margin-bottom: 15px;
        }

        .product-description {
            color: #666;
            font-size: 0.9rem;
            line-height: 1.5;
            margin-bottom: 15px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        .add-to-cart-btn {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            border: none;
            border-radius: 25px;
            padding: 10px 20px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            width: 100%;
            transition: transform 0.2s;
        }

        .add-to-cart-btn:hover {
            transform: translateY(-2px);
        }

        .no-results {
            text-align: center;
            background: white;
            border-radius: 15px;
            padding: 50px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        }

        .no-results i {
            font-size: 4rem;
            color: #ccc;
            margin-bottom: 20px;
        }

        .no-results h2 {
            color: #666;
            margin-bottom: 15px;
        }

        .no-results p {
            color: #999;
            margin-bottom: 20px;
        }

        .back-home-btn {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            text-decoration: none;
            padding: 12px 25px;
            border-radius: 25px;
            font-weight: 600;
            transition: transform 0.2s;
            display: inline-block;
        }

        .back-home-btn:hover {
            transform: translateY(-2px);
        }

        .highlight {
            background: yellow;
            padding: 2px 4px;
            border-radius: 3px;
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

        .cart-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1rem;
            padding-bottom: 1rem;
            border-bottom: 1px solid #eee;
        }

        .cart-header h3 {
            margin: 0;
            color: #333;
        }

        .close-cart-btn {
            background: #ff4757;
            color: white;
            border: none;
            border-radius: 5px;
            padding: 5px 10px;
            cursor: pointer;
            font-size: 12px;
        }

        .cart-items {
            margin-bottom: 1rem;
        }

        .cart-item {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 10px 0;
            border-bottom: 1px solid #f0f0f0;
        }

        .cart-item img {
            width: 50px;
            height: 50px;
            object-fit: cover;
            border-radius: 5px;
        }

        .cart-item-info h4 {
            margin: 0;
            font-size: 14px;
            color: #333;
        }

        .cart-item-info p {
            margin: 5px 0 0 0;
            font-size: 12px;
            color: #666;
        }

        .remove-item-btn {
            background: #ff4757;
            color: white;
            border: none;
            border-radius: 50%;
            width: 25px;
            height: 25px;
            cursor: pointer;
            font-size: 10px;
        }

        .empty-cart {
            text-align: center;
            color: #999;
            font-style: italic;
        }

        .cart-footer {
            text-align: center;
        }

        .view-cart-btn {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            text-decoration: none;
            padding: 10px 20px;
            border-radius: 25px;
            font-size: 14px;
            font-weight: 600;
            display: inline-block;
        }

        @media (max-width: 768px) {
            .hamburger-icon {
                display: flex;
            }

            .menu-wrapper {
                display: block;
            }

            .hamburger-toggle:checked ~ .menu-overlay {
                display: block;
            }

            .hamburger-toggle:checked ~ .menu-wrapper {
                transform: translateX(0);
            }

            .navbar-center {
                display: none;
            }

            .navbar-right {
                display: none;
            }

            .search input {
                width: 150px;
            }

            .search-form input {
                width: 200px;
            }

            .results-grid {
                grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
                gap: 20px;
            }

            .main-content {
                padding: 0 15px;
                margin: 20px auto;
            }

            .cart-panel {
                position: fixed;
                top: 80px;
                right: 10px;
                left: 10px;
                width: auto;
                max-height: 60vh;
            }
        }

        @media (max-width: 1024px) and (min-width: 769px) {
            .navbar-container {
                flex-wrap: wrap;
            }
        }
    </style>
</head>
<body>
    <header class="navbar">
        <div class="navbar-container">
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
                                <input type="text" name="q" placeholder="Tìm kiếm sản phẩm..." value="${searchQuery}" required>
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
                            <form action="<%= request.getContextPath() %>/search" method="GET" style="display: flex; align-items: center; gap: 10px;">
                                <input type="text" name="q" placeholder="Tìm kiếm sản phẩm..." value="${searchQuery}" required>
                                <button type="submit"><i class="fas fa-search" style="color: white;"></i></button>
                            </form>
                        </li>
                    </ul>
                </nav>
            </div>

            <div class="navbar-right">
                <ul class="menu-list auth-menu">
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

            <div class="navbar-cart cart-desktop">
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

    <div class="main-content">
        <div class="search-header">
            <h1><i class="fas fa-search"></i> Kết quả tìm kiếm</h1>
            <p>Tìm thấy <strong>${totalResults}</strong> sản phẩm cho từ khóa "<strong>${searchQuery}</strong>"</p>
            
            <form class="search-form" action="<%= request.getContextPath() %>/search" method="GET">
                <input type="text" name="q" placeholder="Tìm kiếm sản phẩm..." value="${searchQuery}" required>
                <button type="submit"><i class="fas fa-search"></i> Tìm kiếm</button>
            </form>
        </div>

        <c:choose>
            <c:when test="${not empty searchResults}">
                <div class="results-grid">
                    <c:forEach var="product" items="${searchResults}">
                        <div class="product-card" onclick="window.location.href='<%= request.getContextPath() %>/product-detail?id=${product.id}'">
                            <img src="<%= request.getContextPath() %>/thumb/product_${product.id}.png" alt="${product.tenSanPham}" class="product-image" onerror="this.src='<%= request.getContextPath() %>/thumb/product_1.png'; this.onerror=null;">
                            <div class="product-info">
                                <h3 class="product-name">${product.tenSanPham}</h3>
                                <div class="product-price">
                                    <fmt:formatNumber value="${product.gia}" type="currency" currencySymbol="₫" maxFractionDigits="0"/>
                                </div>
                                <p class="product-description">${product.moTa}</p>
                                <button class="add-to-cart-btn" onclick="event.stopPropagation(); addToCart(${product.id})">
                                    <i class="fas fa-shopping-cart"></i> Thêm vào giỏ
                                </button>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="no-results">
                    <i class="fas fa-search"></i>
                    <h2>Không tìm thấy sản phẩm</h2>
                    <p>Không có sản phẩm nào phù hợp với từ khóa "<strong>${searchQuery}</strong>"</p>
                    <p>Hãy thử với từ khóa khác hoặc quay về trang chủ</p>
                    <a href="<%= request.getContextPath() %>/home" class="back-home-btn">
                        <i class="fas fa-home"></i> Về trang chủ
                    </a>
                </div>
            </c:otherwise>
        </c:choose>
    </div>

    <div class="cart-panel hidden" id="cartPanel">
        <div class="cart-header">
            <h3><i class="fas fa-shopping-cart"></i> Giỏ hàng</h3>
            <button class="close-cart-btn" onclick="toggleCartPanel()">Đóng</button>
        </div>
        <div class="cart-items">
            <c:choose>
                <c:when test="${not empty sessionScope.cart}">
                    <c:forEach var="entry" items="${sessionScope.cart}">
                        <c:set var="productId" value="${entry.key}"/>
                        <c:set var="quantity" value="${entry.value}"/>
                        <div class="cart-item">
                            <img src="<%= request.getContextPath() %>/thumb/product_${productId}.png" alt="Product">
                            <div class="cart-item-info">
                                <h4>Sản phẩm ${productId}</h4>
                                <p>Số lượng: ${quantity}</p>
                            </div>
                            <button class="remove-item-btn" onclick="removeFromCart(${productId})">
                                <i class="fas fa-trash"></i>
                            </button>
                        </div>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <p class="empty-cart">Giỏ hàng trống</p>
                </c:otherwise>
            </c:choose>
        </div>
        <div class="cart-footer">
            <a href="<%= request.getContextPath() %>/cart.jsp" class="view-cart-btn">Xem giỏ hàng</a>
        </div>
    </div>

    <script>
        function toggleCartPanel() {
            const cartPanel = document.getElementById('cartPanel');
            cartPanel.classList.toggle('hidden');
        }

        function removeFromCart(productId) {
            fetch('<%= request.getContextPath() %>/cart', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: 'action=remove&productId=' + productId
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    location.reload();
                } else {
                    alert('Có lỗi xảy ra: ' + data.message);
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Có lỗi xảy ra khi xóa sản phẩm');
            });
        }

        function addToCart(productId) {
            fetch('<%= request.getContextPath() %>/cart', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: 'action=add&productId=' + productId + '&quantity=1'
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('Đã thêm sản phẩm vào giỏ hàng!');
                } else {
                    alert('Có lỗi xảy ra: ' + data.message);
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('Có lỗi xảy ra khi thêm vào giỏ hàng');
            });
        }

        function highlightSearchTerm() {
            const searchQuery = '${searchQuery}';
            if (searchQuery) {
                const productNames = document.querySelectorAll('.product-name');
                productNames.forEach(element => {
                    const text = element.textContent;
                    const highlightedText = text.replace(
                        new RegExp(searchQuery, 'gi'),
                        function(match) { return '<span class="highlight">' + match + '</span>'; }
                    );
                    element.innerHTML = highlightedText;
                });
            }
        }

        document.addEventListener('DOMContentLoaded', highlightSearchTerm);
    </script>
</body>
</html> 