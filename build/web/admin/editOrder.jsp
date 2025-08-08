<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="model.Product" %> <%-- Đảm bảo import đúng lớp Product của bạn --%>
<%
    HttpSession currentSession = request.getSession(false);
    if (currentSession == null || currentSession.getAttribute("isAdmin") == null || !(Boolean)currentSession.getAttribute("isAdmin")) {
        response.sendRedirect(request.getContextPath() + "/taikhoan.jsp?error=Bạn không có quyền truy cập trang quản trị.");
        return;
    }
    String adminUsername = (String) currentSession.getAttribute("loggedInUser");
    if (adminUsername == null) { adminUsername = "Admin"; }

    Product productToEdit = (Product) request.getAttribute("productToEdit");

    if (productToEdit == null) {
        response.sendRedirect(request.getContextPath() + "/ProductManagementServlet?message=Không tìm thấy sản phẩm để chỉnh sửa.&messageType=error");
        return;
    }

    String message = (String) request.getAttribute("message");
    String messageType = (String) request.getAttribute("messageType");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sửa Sản phẩm - Admin</title>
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

        /* Edit Product Form Styles */
        .edit-form-section {
            background: #fff;
            padding: 2rem;
            border-radius: 10px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.05);
            max-width: 700px;
            margin: 2rem auto;
        }

        .edit-form-section h2 {
            margin-bottom: 1.5rem;
            color: #333;
            border-bottom: 1px solid #eee;
            padding-bottom: 0.8rem;
        }

        .edit-form-section .form-group {
            margin-bottom: 1.2rem;
        }

        .edit-form-section .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: bold;
            color: #555;
        }

        .edit-form-section .form-group input[type="text"],
        .edit-form-section .form-group input[type="number"],
        .edit-form-section .form-group textarea,
        .edit-form-section .form-group select {
            width: 100%;
            padding: 0.8rem;
            border: 1px solid #ddd;
            border-radius: 8px;
            font-size: 1em;
            transition: border-color 0.3s ease;
        }

        .edit-form-section .form-group input:focus,
        .edit-form-section .form-group textarea:focus,
        .edit-form-section .form-group select:focus {
            border-color: #667eea;
            outline: none;
            box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.1);
        }

        .edit-form-section .current-image {
            margin-top: 1rem;
            text-align: center;
        }

        .edit-form-section .current-image img {
            max-width: 150px;
            height: auto;
            border: 1px solid #eee;
            border-radius: 5px;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
        }

        .edit-form-section .action-buttons {
            display: flex;
            gap: 1rem;
            justify-content: flex-end;
            margin-top: 2rem;
        }

        .edit-form-section .action-buttons button {
            padding: 0.8rem 1.5rem;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-size: 1em;
            font-weight: bold;
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }

        .edit-form-section .action-buttons .submit-btn {
            background: linear-gradient(45deg, #28a745, #218838);
            color: white;
        }

        .edit-form-section .action-buttons .submit-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(40, 167, 69, 0.4);
        }

        .edit-form-section .action-buttons .cancel-btn {
            background-color: #6c757d;
            color: white;
        }

        .edit-form-section .action-buttons .cancel-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(108, 117, 125, 0.4);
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
            .edit-form-section {
                margin: 1rem !important;
                padding: 1.5rem !important;
            }
            .edit-form-section .action-buttons {
                flex-direction: column !important;
            }
            .edit-form-section .action-buttons button {
                width: 100% !important;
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
            .edit-form-section {
                padding: 1rem !important;
                margin: 0.5rem !important;
            }
            .edit-form-section .form-group input,
            .edit-form-section .form-group textarea,
            .edit-form-section .form-group select {
                padding: 0.8rem !important;
            }
        }
    </style>
</head>
<body>
    <header class="navbar">
        <div class="logo">
            <a href="<%= request.getContextPath() %>/home">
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
            <h1><i class="fas fa-box-open"></i> Sửa Sản phẩm</h1>

            <% if (message != null) { %>
                <div class="message <%= messageType %>"><%= message %></div>
            <% } %>

            <div class="edit-form-section">
                <h2>Thông tin sản phẩm: <%= productToEdit.getTenSanPham() %></h2> <%-- Dùng getTenSanPham() --%>
                <form action="<%= request.getContextPath() %>/ProductManagementServlet" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="productId" value="<%= productToEdit.getId() %>"> <%-- Dùng getId() --%>
                    <input type="hidden" name="existingImageUrl" value="<%= productToEdit.getImageUrl() != null ? productToEdit.getImageUrl() : "" %>">

                    <div class="form-group">
                        <label for="tenSanPham">Tên sản phẩm:</label>
                        <input type="text" id="tenSanPham" name="tenSanPham" value="<%= productToEdit.getTenSanPham() %>" required>
                    </div>
                    <div class="form-group">
                        <label for="gia">Giá:</label>
                        <input type="number" id="gia" name="gia" step="0.01" min="0" value="<%= productToEdit.getGia() %>" required>
                    </div>
                    <div class="form-group">
                        <label for="quantity">Số lượng:</label>
                        <input type="number" id="quantity" name="quantity" min="0" value="<%= productToEdit.getSoluongtonkho() %>" required>
                    </div>
                    <div class="form-group">
                        <label for="loaiSanPham">Danh mục:</label>
                        <input type="text" id="loaiSanPham" name="loaiSanPham" value="<%= productToEdit.getLoaiSanPham() != null ? productToEdit.getLoaiSanPham() : "" %>"> <%-- Dùng getLoaiSanPham() --%>
                    </div>
                    <div class="form-group">
                        <label for="moTa">Mô tả:</label>
                        <textarea id="moTa" name="moTa" rows="4"><%= productToEdit.getMoTa() != null ? productToEdit.getMoTa() : "" %></textarea> <%-- Dùng getMoTa() --%>
                    </div>
                    <div class="form-group">
                        <label for="productImage">Ảnh sản phẩm mới (để trống nếu không đổi):</label>
                        <input type="file" id="productImage" name="productImage">
                        <% if (productToEdit.getImageUrl() != null && !productToEdit.getImageUrl().isEmpty()) { %>
                            <div class="current-image">
                                <p>Ảnh hiện tại:</p>
                                <img src="<%= request.getContextPath() %>/<%= productToEdit.getImageUrl() %>" alt="Current Product Image">
                            </div>
                        <% } else { %>
                            <p class="current-image">Chưa có ảnh sản phẩm.</p>
                        <% } %>
                    </div>

                    <div class="action-buttons">
                        <button type="submit" class="submit-btn"><i class="fas fa-save"></i> Lưu Thay đổi</button>
                        <button type="button" class="cancel-btn" onclick="window.location.href='<%= request.getContextPath() %>/ProductManagementServlet'"><i class="fas fa-times-circle"></i> Hủy</button>
                    </div>
                </form>
            </div>
        </main>
    </div>
</body>
</html>