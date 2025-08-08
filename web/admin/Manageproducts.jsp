<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Product" %> <%-- Đảm bảo import đúng lớp Product của bạn --%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %> <%-- Import JSTL Core --%>

<%
    // Kiểm tra session admin (logic bảo mật)
    HttpSession currentSession = request.getSession(false);
    if (currentSession == null || currentSession.getAttribute("isAdmin") == null || !(Boolean)currentSession.getAttribute("isAdmin")) {
        response.sendRedirect(request.getContextPath() + "/taikhoan.jsp?error=Bạn không có quyền truy cập trang quản trị.");
        return;
    }
    String adminUsername = (String) currentSession.getAttribute("loggedInUser");
    if (adminUsername == null) { adminUsername = "Admin"; }

    // Lấy dữ liệu sản phẩm, thông báo từ request scope (được gửi từ ProductManagementServlet)
    List<Product> productList = (List<Product>) request.getAttribute("productList");
    String message = (String) request.getAttribute("message");
    String messageType = (String) request.getAttribute("messageType"); // "success" or "error"
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý Sản phẩm - Admin</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
        /* CSS CỦA BẠN (giữ nguyên) */
        .add-product-section {
            margin-bottom: 2rem;
            background: #fff;
            padding: 1.5rem;
            border-radius: 10px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
        }
        .add-product-section h2 {
            margin-bottom: 1rem;
            color: #333;
        }
        .add-product-section form {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1rem;
        }
        .add-product-section .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: bold;
        }
        .add-product-section .form-group input,
        .add-product-section .form-group textarea,
        .add-product-section .form-group select {
            width: 100%;
            padding: 0.7rem;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 1em;
        }
        .add-product-section .full-width {
            grid-column: 1 / -1;
        }
        .add-product-section button {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            padding: 0.8rem 1.5rem;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-size: 1em;
            font-weight: bold;
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        .add-product-section button:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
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
        .action-buttons {
            display: flex;
            gap: 5px;
            justify-content: center;
        }
        .action-buttons button, .action-buttons a {
            padding: 8px 12px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 0.9em;
            text-decoration: none;
            color: white;
            transition: opacity 0.3s ease;
        }
        .action-buttons .edit-btn {
            background-color: #28a745;
        }
        .action-buttons .delete-btn {
            background-color: #dc3545;
        }
        .action-buttons button:hover, .action-buttons a:hover {
            opacity: 0.8;
        }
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
        /* THÊM HOẶC CẬP NHẬT CSS TỪ admin.css DƯỚI ĐÂY NẾU BẠN CHƯA CÓ */
        /* Để Navbar hoạt động đúng với 3 phần tử (left, center, right) */
        body {
            font-family: 'Arial', sans-serif;
            line-height: 1.6;
            color: #333;
            background: #f4f7f6; /* Lighter background for admin panel */
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }

        * {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

body {
    font-family: 'Arial', sans-serif;
    line-height: 1.6;
    color: #333;
    background: #f4f7f6; /* Lighter background for admin panel */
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
        .admin-header-right { /* Giữ style này cho header admin riêng */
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
            background: #2c3e50; /* Dark sidebar */
            color: white;
            padding: 2rem 0;
            box-shadow: 2px 0 10px rgba(0,0,0,0.1);
            min-height: calc(100vh - 80px); /* Adjust based on navbar height */
            position: sticky;
            top: 80px; /* Stick right below the navbar */
            align-self: flex-start; /* Important for sticky in flex containers */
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

        /* User Info in Navbar (cập nhật để phù hợp với flex trong li) */
        .user-info {
            display: flex; /* Chuyển user-info thành flex container */
            align-items: center;
            gap: 8px; /* Khoảng cách giữa icon, tên và nút */
            color: #333;
            font-weight: 500;
            background: rgba(255, 255, 255, 0.5); /* Background nhẹ nhàng cho user info */
            padding: 0.5rem 1rem;
            border-radius: 25px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.05);
        }
        .user-info .fas {
            color: #667eea;
            font-size: 1.1rem;
        }
        .user-info span {
            white-space: nowrap; /* Ngăn không cho tên bị xuống dòng */
            max-width: 150px; /* Giới hạn chiều rộng tên */
            overflow: hidden;
            text-overflow: ellipsis; /* Thêm dấu "..." nếu tên quá dài */
        }
        .user-info a { /* Style cho nút đăng xuất */
            background: linear-gradient(45deg, #ff4757, #cc2a36);
            color: white !important;
            padding: 0.3rem 0.8rem; /* Nút nhỏ hơn một chút */
            border-radius: 20px;
            text-decoration: none;
            transition: all 0.3s ease;
            font-size: 0.9em;
        }
        .user-info a:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 10px rgba(255, 71, 87, 0.4);
        }

        /* Responsive Design */
        @media (max-width: 992px) { /* breakpoint cho tablet/lớn hơn mobile */
            .navbar-container {
                flex-direction: column; /* Xếp các phần tử thành cột */
                align-items: flex-start; /* Căn trái khi xếp cột */
            }
            .navbar-left, .navbar-center, .navbar-right {
                width: 100%; /* Mỗi phần tử chiếm toàn bộ chiều rộng */
                justify-content: center; /* Căn giữa nội dung trong mỗi phần */
            }
            .menu-list {
                flex-wrap: wrap;
                justify-content: center; /* Căn giữa các mục menu */
                gap: 1rem; /* Giảm gap cho màn hình nhỏ */
                margin-top: 0.5rem;
            }
            .user-info {
                margin-top: 0.5rem;
            }
            .search input {
                width: 150px; /* Điều chỉnh lại kích thước input search */
            }
        }

        @media (max-width: 768px) {
            .navbar {
                flex-direction: column; /* Thêm để navbar cũng responsive */
                padding: 1rem;
            }
            .admin-header-right { /* Thêm để header admin responsive */
                margin-top: 1rem;
                width: 100%;
                justify-content: center;
            }
            .navbar-container {
                gap: 0.5rem;
            }
            /* .menu-list (nếu có, không tìm thấy trong code bạn cung cấp) */
            /* .menu-list {
                gap: 0.5rem;
                flex-direction: column;
                align-items: center;
            }
            .menu-list li {
                width: 100%;
                text-align: center;
            }
            .menu-list a, .user-info {
                width: calc(100% - 20px);
                justify-content: center;
                margin: 0.2rem auto;
            } */
            .user-info a {
                padding: 0.5rem 1rem;
            }
            /* .dropdown-content, .search, .cart (nếu có) */

            /* Admin Layout Responsive */
            .admin-wrapper {
                flex-direction: column;
            }
            .admin-sidebar {
                width: 100%;
                min-height: auto;
                padding: 1rem 0;
                position: static;
                top: auto;
                align-self: auto;
            }
            .admin-sidebar ul {
                display: flex;
                flex-wrap: wrap;
                justify-content: center;
                gap: 0.5rem;
            }
            .admin-sidebar ul li a {
                padding: 0.8rem 1rem;
                border-left: none;
                border-bottom: 3px solid transparent;
                text-align: center;
            }
            .admin-sidebar ul li a:hover,
            .admin-sidebar ul li a.active {
                border-left-color: transparent;
                border-bottom-color: #667eea;
            }
            .admin-sidebar ul li a i {
                margin-right: 0;
                display: block;
                margin-bottom: 5px;
            }
            .admin-content {
                margin: 1rem;
                padding: 1.5rem;
            }
            .admin-stats { /* Chỉ áp dụng nếu bạn có phần stats trên trang này */
                grid-template-columns: 1fr;
            }
            .add-product-section form {
                grid-template-columns: 1fr; /* Stack columns on small screens */
            }
            .report-filter { /* Chỉ áp dụng nếu bạn có phần filter trên trang này */
                flex-direction: column;
                align-items: flex-start;
            }

            /* --- Product List Vertical Layout for small screens --- */
            .table-container {
                padding: 0;
                box-shadow: none;
                background: transparent;
            }

            table {
                border-collapse: separate;
                border-spacing: 0 15px;
                width: 100%;
            }

            table thead {
                display: none; /* Ẩn tiêu đề bảng truyền thống */
            }

            table tr {
                display: block; /* Biến mỗi hàng thành một block element */
                margin-bottom: 15px; /* Khoảng cách giữa các sản phẩm */
                background: #fff; /* Nền trắng cho mỗi sản phẩm */
                border: 1px solid #ddd;
                border-radius: 10px;
                box-shadow: 0 5px 15px rgba(0,0,0,0.05); /* Đổ bóng nhẹ cho mỗi card */
                padding: 15px;
                transition: transform 0.2s ease;
            }

            table tr:hover {
                transform: translateY(-3px); /* Hiệu ứng hover nhẹ */
                box-shadow: 0 8px 20px rgba(0,0,0,0.1);
            }

            table td {
                display: flex; /* Biến mỗi ô thành một flex item để căn chỉnh nội dung */
                justify-content: space-between; /* Đẩy nội dung và nhãn ra hai bên */
                align-items: center;
                padding: 8px 0; /* Giảm padding cho các ô */
                border: none; /* Bỏ border của các ô */
                border-bottom: 1px dashed #eee; /* Thêm đường kẻ dưới cho mỗi dòng thông tin */
            }

            table td:last-child {
                border-bottom: none; /* Loại bỏ đường kẻ dưới ở ô cuối cùng */
                margin-top: 10px; /* Thêm khoảng cách trên nút hành động */
                padding-top: 10px; /* Tăng padding trên nút hành động */
                flex-direction: column; /* Xếp các nút hành động theo chiều dọc */
                align-items: flex-start; /* Căn trái các nút hành động */
                gap: 8px; /* Khoảng cách giữa các nút */
            }

            table td::before {
                content: attr(data-label); /* Hiển thị nhãn từ thuộc tính data-label */
                font-weight: bold;
                color: #555;
                min-width: 90px; /* Đảm bảo nhãn có đủ không gian */
                text-align: left;
                flex-shrink: 0; /* Ngăn nhãn bị co lại */
            }

            .action-buttons {
                width: 100%; /* Nút hành động chiếm toàn bộ chiều rộng */
                flex-direction: row; /* Giữ các nút cạnh nhau nếu có đủ không gian, hoặc sẽ tự xuống dòng */
                justify-content: flex-start; /* Căn trái các nút */
                gap: 8px; /* Khoảng cách giữa các nút */
                flex-wrap: wrap; /* Cho phép các nút xuống dòng */
            }
        }

        @media (max-width: 480px) {
            .container {
                padding: 0 1rem;
            }
            .hero-content h1 {
                font-size: 2rem;
            }
            .stats-grid {
                grid-template-columns: 1fr;
            }
            .stat-number {
                font-size: 2.5rem;
            }
            table td {
                flex-direction: column; /* Trên màn hình rất nhỏ, nhãn và giá trị xuống dòng */
                align-items: flex-start; /* Căn trái cả nhãn và giá trị */
            }
            table td::before {
                margin-bottom: 3px; /* Khoảng cách giữa nhãn và giá trị */
            }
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
    </style>
</head>
<body>
  <header class="navbar">
        <div class="logo">
            <a href="<%= request.getContextPath() %>/admin/adminDashboard.jsp">
                <img src="<%= request.getContextPath() %>/thumb/logo.png" alt="Logo" >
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
                <li><a href="<%= request.getContextPath() %>/ProductManagementServlet" class="active"><i class="fas fa-boxes"></i> Quản lý Sản phẩm</a></li>
                <li><a href="<%= request.getContextPath() %>/OrderManagementServlet"><i class="fas fa-shopping-cart"></i> Quản lý Đơn hàng</a></li>
                <li><a href="<%= request.getContextPath() %>/ReportServlet"><i class="fas fa-chart-line"></i> Báo cáo & Thống kê</a></li>
            </ul>
        </aside>

        <main class="admin-content">
            <h1><i class="fas fa-boxes"></i> Quản lý Sản phẩm</h1>

            <% if (message != null) { %>
                <div class="message <%= messageType %>"><%= message %></div>
            <% } %>

            <div class="add-product-section">
                <h2>Thêm Sản phẩm mới</h2>
                <form action="<%= request.getContextPath() %>/ProductManagementServlet" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="action" value="add">
                    <div class="form-group">
                        <label for="tenSanPham">Tên sản phẩm:</label>
                        <input type="text" id="tenSanPham" name="tenSanPham" required>
                    </div>
                    <div class="form-group">
                        <label for="gia">Giá:</label>
                        <input type="number" id="gia" name="gia" step="0.01" min="0" required>
                    </div>
                    <div class="form-group">
                        <label for="quantity">Số lượng:</label>
                        <input type="number" id="quantity" name="quantity" min="0" required>
                    </div>
                    <div class="form-group">
                        <label for="loaiSanPham">Danh mục:</label>
                        <input type="text" id="loaiSanPham" name="loaiSanPham"> <%-- Hoặc dùng <select> với danh mục từ DB --%>
                    </div>
                    <div class="form-group full-width">
                        <label for="moTa">Mô tả:</label>
                        <textarea id="moTa" name="moTa" rows="4"></textarea>
                    </div>
                    <div class="form-group full-width">
                        <label for="productImage">Ảnh sản phẩm:</label>
                        <input type="file" id="productImage" name="productImage">
                    </div>
                    <div class="form-group full-width">
                        <button type="submit"><i class="fas fa-plus-circle"></i> Thêm Sản phẩm</button>
                    </div>
                </form>
            </div>

            <div class="table-container">
                <h2>Danh sách Sản phẩm</h2>
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Tên sản phẩm</th>
                            <th>Giá</th>
                            <th>Số lượng</th>
                            <th>Danh mục</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% if (productList != null && !productList.isEmpty()) { %>
                            <% for (Product product : productList) { %>
                                <tr>
                                    <td data-label="ID"><%= product.getId() %></td>
                                    <td data-label="Tên sản phẩm"><%= product.getTenSanPham() %></td>
                                    <td data-label="Giá"><%= String.format("%,.2f", product.getGia()) %></td>
                                    <td data-label="Số lượng"><%= product.getSoluongtonkho() %></td>
                                    <td data-label="Danh mục"><%= product.getLoaiSanPham() %></td>
                                    <td data-label="Thao tác" class="action-buttons">
                                        <a href="<%= request.getContextPath() %>/ProductManagementServlet?action=editForm&productId=<%= product.getId() %>" class="edit-btn"><i class="fas fa-edit"></i> Sửa</a>
                                        <form action="<%= request.getContextPath() %>/ProductManagementServlet" method="post" style="display:inline;" onsubmit="return confirm('Bạn có chắc chắn muốn xóa sản phẩm này?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="productId" value="<%= product.getId() %>">
                                            <button type="submit" class="delete-btn"><i class="fas fa-trash-alt"></i> Xóa</button>
                                        </form>
                                    </td>
                                </tr>
                            <% } %>
                        <% } else { %>
                            <tr><td colspan="6">Không có sản phẩm nào để hiển thị.</td></tr>
                        <% } %>
                    </tbody>
                </table>
            </div>
        </main>
    </div>
</body>
</html>