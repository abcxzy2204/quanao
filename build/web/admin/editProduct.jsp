<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="model.Product" %>

<%
    // Kiểm tra session admin
    HttpSession currentSession = request.getSession(false);
    if (currentSession == null || currentSession.getAttribute("isAdmin") == null || !(Boolean)currentSession.getAttribute("isAdmin")) {
        response.sendRedirect(request.getContextPath() + "/taikhoan.jsp?error=Bạn không có quyền truy cập trang quản trị.");
        return;
    }
    
    Product productToEdit = (Product) request.getAttribute("productToEdit");
    if (productToEdit == null) {
        response.sendRedirect(request.getContextPath() + "/ProductManagementServlet?action=list");
        return;
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chỉnh sửa Sản phẩm - Admin</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
        body {
            font-family: 'Arial', sans-serif;
            line-height: 1.6;
            color: #333;
            background: #f4f7f6;
            margin: 0;
            padding: 0;
        }
        
        .navbar {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            padding: 1rem 2rem;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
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
        
        .container {
            max-width: 800px;
            margin: 2rem auto;
            padding: 2rem;
            background: white;
            border-radius: 10px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
        
        .form-group {
            margin-bottom: 1.5rem;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: bold;
            color: #333;
        }
        
        .form-group input,
        .form-group textarea,
        .form-group select {
            width: 100%;
            padding: 0.8rem;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 1em;
            transition: border-color 0.3s ease;
        }
        
        .form-group input:focus,
        .form-group textarea:focus,
        .form-group select:focus {
            outline: none;
            border-color: #667eea;
            box-shadow: 0 0 0 2px rgba(102, 126, 234, 0.2);
        }
        
        .btn {
            padding: 0.8rem 1.5rem;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 1em;
            font-weight: bold;
            text-decoration: none;
            display: inline-block;
            transition: all 0.3s ease;
        }
        
        .btn-primary {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
        }
        
        .btn-secondary {
            background: #6c757d;
            color: white;
        }
        
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }
        
        .btn-group {
            display: flex;
            gap: 1rem;
            margin-top: 2rem;
        }
        
        .current-image {
            max-width: 200px;
            max-height: 200px;
            border-radius: 5px;
            margin-top: 0.5rem;
        }
        
        .message {
            padding: 1rem;
            border-radius: 5px;
            margin-bottom: 1rem;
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
    </style>
</head>
<body>
    <header class="navbar">
        <div class="logo">
            <img src="<%= request.getContextPath() %>/thumb/logo.png" alt="Logo">
        </div>
        <div class="admin-header-right">
            <span class="admin-username">
                <i class="fas fa-user-shield"></i> Xin chào, Admin!
            </span>
            <a href="<%= request.getContextPath() %>/LogoutServlet" class="logout-btn">
                <i class="fas fa-sign-out-alt"></i> Đăng xuất
            </a>
        </div>
    </header>

    <div class="container">
        <h1><i class="fas fa-edit"></i> Chỉnh sửa Sản phẩm</h1>
        
        <% if (request.getAttribute("message") != null) { %>
            <div class="message <%= request.getAttribute("messageType") %>">
                <%= request.getAttribute("message") %>
            </div>
        <% } %>
        
        <form action="<%= request.getContextPath() %>/ProductManagementServlet" method="post" enctype="multipart/form-data">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="productId" value="<%= productToEdit.getId() %>">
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
                <input type="text" id="loaiSanPham" name="loaiSanPham" value="<%= productToEdit.getLoaiSanPham() != null ? productToEdit.getLoaiSanPham() : "" %>">
            </div>
            
            <div class="form-group">
                <label for="moTa">Mô tả:</label>
                <textarea id="moTa" name="moTa" rows="4"><%= productToEdit.getMoTa() != null ? productToEdit.getMoTa() : "" %></textarea>
            </div>
            
            <div class="form-group">
                <label for="productImage">Ảnh sản phẩm:</label>
                <input type="file" id="productImage" name="productImage" accept="image/*">
                <% if (productToEdit.getImageUrl() != null && !productToEdit.getImageUrl().isEmpty()) { %>
                    <div>
                        <p>Ảnh hiện tại:</p>
                        <img src="<%= request.getContextPath() %>/<%= productToEdit.getImageUrl() %>" alt="Current Image" class="current-image">
                    </div>
                <% } %>
            </div>
            
            <div class="btn-group">
                <button type="submit" class="btn btn-primary">
                    <i class="fas fa-save"></i> Cập nhật Sản phẩm
                </button>
                <a href="<%= request.getContextPath() %>/ProductManagementServlet?action=list" class="btn btn-secondary">
                    <i class="fas fa-arrow-left"></i> Quay lại
                </a>
            </div>
        </form>
    </div>
</body>
</html>
