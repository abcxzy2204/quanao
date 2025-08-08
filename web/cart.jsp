<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ page import="dal.ProductDAO, model.Product, java.util.Map, java.util.LinkedHashMap" %>
<%
    Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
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
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Giỏ hàng của bạn</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body { 
            font-family: 'Arial', sans-serif; 
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            line-height: 1.6;
            color: #333;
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

        /* Cart Page Specific Styles */
        .cart-container { 
            max-width: 900px; 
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
        
        table { 
            width: 100%; 
            border-collapse: collapse; 
            margin-bottom: 24px; 
        }
        
        th, td { 
            padding: 14px 10px; 
            text-align: center; 
        }
        
        th { 
            background: linear-gradient(90deg, #667eea 0%, #764ba2 100%); 
            color: #fff; 
        }
        
        tr:nth-child(even) { 
            background: #f8f8fc; 
        }
        
        img { 
            width: 70px; 
            height: 70px; 
            object-fit: cover; 
            border-radius: 8px; 
        }
        
        .actions form { 
            display: inline; 
        }
        
        .actions button { 
            background: #ff4757; 
            color: #fff; 
            border: none; 
            border-radius: 5px; 
            padding: 6px 14px; 
            cursor: pointer; 
            transition: background 0.2s; 
        }
        
        .actions button:hover { 
            background: #d63031; 
        }
        
        .update-btn { 
            background: #00b894; 
            margin-left: 6px; 
        }
        
        .update-btn:hover { 
            background: #0984e3; 
        }
        
        .total { 
            text-align: right; 
            font-size: 1.2em; 
            color: #222f3e; 
            margin-top: 18px; 
        }
        
        .empty { 
            text-align: center; 
            color: #888; 
            margin: 40px 0; 
            font-size: 1.2em; 
        }
        
        .checkout-btn { 
            background: linear-gradient(90deg, #667eea 0%, #764ba2 100%); 
            color: #fff; 
            border: none; 
            border-radius: 25px; 
            padding: 12px 36px; 
            font-size: 1.1em; 
            font-weight: 600; 
            cursor: pointer; 
            margin-top: 24px; 
            display: block; 
            margin-left: auto; 
            margin-right: 0; 
            transition: background 0.2s; 
        }
        
        .checkout-btn:hover { 
            background: linear-gradient(90deg, #764ba2 0%, #667eea 100%); 
        }
        
        .checkout-btn:disabled { 
            background: #ccc; 
            cursor: not-allowed; 
        }
        
        .continue-shopping { 
            text-align: center; 
            margin-top: 20px; 
        }
        
        .continue-shopping a { 
            color: #667eea; 
            text-decoration: none; 
            font-weight: 600; 
        }
        
        .continue-shopping a:hover { 
            text-decoration: underline; 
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

            .cart-container {
                margin: 20px;
                padding: 20px;
            }

            .cart-panel {
                right: 10px;
                left: 10px;
                min-width: auto;
            }
        }
    </style>
</head>
<body>
    <!-- Header/Navbar -->
    <header class="navbar">
        <div class="navbar-container">
            <div class="navbar-left">
                <div class="logo">
                    <a href="<%= request.getContextPath() %>/home">
                        <img src="<%= request.getContextPath() %>/thumb/logo.png" alt="Logo" style="height:60px;">
                    </a>
                </div>
            </div>

            <div class="navbar-center">
                <nav class="menu">
                    <ul class="menu-list">
                        <li><a href="<%= request.getContextPath() %>/home">Trang Chủ</a></li>
                        <li><a href="<%= request.getContextPath() %>/gioithieu.jsp">Giới thiệu</a></li>
                        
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

            <div class="navbar-right">
                <ul class="menu-list auth-menu">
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

    <!-- Cart Panel -->
    <div id="cart-panel" class="cart-panel hidden">
        <h3><i class="fas fa-shopping-cart"></i> Giỏ hàng</h3>
        <button class="close-cart-btn" onclick="toggleCartPanel()">Đóng</button>
        <c:choose>
            <c:when test="${not empty sessionScope.cart}">
                <ul class="cart-items">
                    <% Map<Integer, Integer> cartPanel = (Map<Integer, Integer>) session.getAttribute("cart");
                       ProductDAO productDAOPanel = new ProductDAO();
                       double totalAmountPanel = 0;
                       Map<Product, Integer> cartDetailsPanel = new LinkedHashMap<>();
                       if (cartPanel != null) {
                         for (Map.Entry<Integer, Integer> entry : cartPanel.entrySet()) {
                           Product p = productDAOPanel.getProductById(entry.getKey());
                           if (p != null) {
                             cartDetailsPanel.put(p, entry.getValue());
                             totalAmountPanel += p.getGia() * entry.getValue();
                           }
                         }
                       }
                    %>
                    <% for (Map.Entry<Product, Integer> entry : cartDetailsPanel.entrySet()) { Product p = entry.getKey(); int qty = entry.getValue(); %>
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
                <div class="cart-total">Tổng: <fmt:formatNumber value="<%= totalAmountPanel %>" type="currency" currencySymbol="đ"/></div>
                <a href="cart.jsp" class="checkout-btn" style="width:100%;display:block;text-align:center;margin-top:12px;">Xem chi tiết & Thanh toán</a>
            </c:when>
            <c:otherwise>
                <div style="text-align:center;color:#888;margin:24px 0;">Giỏ hàng của bạn đang trống.</div>
            </c:otherwise>
        </c:choose>
    </div>

    <!-- Main Content -->
    <div class="cart-container">
        <h2><i class="fas fa-shopping-cart"></i> Giỏ hàng của bạn</h2>
        <c:choose>
            <c:when test="${not empty sessionScope.cart}">
                <table>
                    <tr>
                        <th>Ảnh</th>
                        <th>Tên sản phẩm</th>
                        <th>Giá</th>
                        <th>Số lượng</th>
                        <th>Thành tiền</th>
                        <th>Hành động</th>
                    </tr>
                    <% for (Map.Entry<Product, Integer> entry : cartDetails.entrySet()) { Product p = entry.getKey(); int qty = entry.getValue(); %>
                    <tr>
                        <td><img src="<%= request.getContextPath() %>/thumb/<%= p.getImageUrl() %>" alt="<%= p.getTenSanPham() %>"></td>
                        <td><%= p.getTenSanPham() %></td>
                        <td><fmt:formatNumber value="<%= p.getGia() %>" type="currency" currencySymbol="đ"/></td>
                        <td>
                            <form action="cart" method="post" style="display:inline;">
                                <input type="hidden" name="productId" value="<%= p.getId() %>">
                                <input type="number" name="quantity" value="<%= qty %>" min="1" style="width:50px;">
                                <button type="submit" class="update-btn">Cập nhật</button>
                            </form>
                        </td>
                        <td><fmt:formatNumber value="<%= p.getGia() * qty %>" type="currency" currencySymbol="đ"/></td>
                        <td class="actions">
                            <form action="cart" method="post" style="display:inline;">
                                <input type="hidden" name="productId" value="<%= p.getId() %>">
                                <input type="hidden" name="remove" value="1">
                                <button type="submit"><i class="fas fa-trash"></i> Xóa</button>
                            </form>
                        </td>
                    </tr>
                    <% } %>
                </table>
                <div class="total">
                    <strong>Tổng cộng: </strong>
                    <fmt:formatNumber value="<%= totalAmount %>" type="currency" currencySymbol="đ"/>
                </div>
                <form action="checkout.jsp" method="get" style="display: inline;">
                    <button type="submit" class="checkout-btn">
                        <i class="fas fa-credit-card"></i> Thanh toán
                    </button>
                </form>
            </c:when>
            <c:otherwise>
                <div class="empty">
                    <i class="fas fa-shopping-cart" style="font-size: 3em; color: #ddd; margin-bottom: 20px;"></i>
                    <p>Giỏ hàng của bạn đang trống.</p>
                    <div class="continue-shopping">
                        <a href="trangchu.jsp"><i class="fas fa-arrow-left"></i> Tiếp tục mua sắm</a>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </div>

    <!-- Footer -->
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