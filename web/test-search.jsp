<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Test Search Function</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            max-width: 800px;
            margin: 50px auto;
            padding: 20px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
        }
        .container {
            background: white;
            padding: 30px;
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
        }
        h1 {
            color: #333;
            text-align: center;
            margin-bottom: 30px;
        }
        .search-form {
            display: flex;
            gap: 10px;
            margin-bottom: 20px;
            justify-content: center;
        }
        .search-form input {
            padding: 12px 20px;
            border: 2px solid #e0e0e0;
            border-radius: 25px;
            width: 300px;
            font-size: 16px;
            outline: none;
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
        }
        .search-form button:hover {
            transform: translateY(-2px);
        }
        .test-links {
            margin-top: 30px;
        }
        .test-links a {
            display: inline-block;
            margin: 10px;
            padding: 10px 20px;
            background: #f0f0f0;
            color: #333;
            text-decoration: none;
            border-radius: 5px;
            transition: background 0.3s;
        }
        .test-links a:hover {
            background: #e0e0e0;
        }
        .info {
            background: #f8f9fa;
            padding: 20px;
            border-radius: 10px;
            margin-top: 20px;
        }
        .info h3 {
            color: #333;
            margin-bottom: 10px;
        }
        .info ul {
            margin: 0;
            padding-left: 20px;
        }
        .info li {
            margin-bottom: 5px;
            color: #666;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>🔍 Test Chức Năng Tìm Kiếm</h1>
        
        <form class="search-form" action="<%= request.getContextPath() %>/search" method="GET">
            <input type="text" name="q" placeholder="Nhập từ khóa tìm kiếm..." required>
            <button type="submit">Tìm kiếm</button>
        </form>
        
        <div class="test-links">
            <h3>Test với các từ khóa mẫu:</h3>
            <a href="<%= request.getContextPath() %>/search?q=áo" target="_blank">Tìm "áo"</a>
            <a href="<%= request.getContextPath() %>/search?q=quần" target="_blank">Tìm "quần"</a>
            <a href="<%= request.getContextPath() %>/search?q=thun" target="_blank">Tìm "thun"</a>
            <a href="<%= request.getContextPath() %>/search?q=khoác" target="_blank">Tìm "khoác"</a>
            <a href="<%= request.getContextPath() %>/search?q=test" target="_blank">Tìm "test" (không có kết quả)</a>
        </div>
        
        <div class="info">
            <h3>📋 Hướng dẫn test:</h3>
            <ul>
                <li>Nhập từ khóa vào ô tìm kiếm và nhấn "Tìm kiếm"</li>
                <li>Hoặc click vào các link test bên trên</li>
                <li>Chức năng sẽ tìm kiếm trong: tên sản phẩm, mô tả, loại sản phẩm</li>
                <li>Kết quả sẽ hiển thị trên trang search-results.jsp</li>
                <li>Nếu không tìm thấy sẽ hiển thị thông báo "Không tìm thấy sản phẩm"</li>
            </ul>
        </div>
        
        <div class="info">
            <h3>🔧 Các tính năng đã implement:</h3>
            <ul>
                <li>✅ SearchServlet xử lý tìm kiếm</li>
                <li>✅ Trang search-results.jsp hiển thị kết quả</li>
                <li>✅ Form search hoạt động trên tất cả các trang</li>
                <li>✅ Highlight từ khóa tìm kiếm</li>
                <li>✅ Responsive design</li>
                <li>✅ Thêm vào giỏ hàng từ trang kết quả</li>
            </ul>
        </div>
        
        <div class="info">
            <h3>📁 Files đã tạo/sửa:</h3>
            <ul>
                <li>✅ src/java/Servlet/SearchServlet.java (mới)</li>
                <li>✅ web/search-results.jsp (mới)</li>
                <li>✅ web/test-search.jsp (mới)</li>
                <li>✅ Cập nhật search form trong tất cả các trang JSP</li>
            </ul>
        </div>
    </div>
</body>
</html> 