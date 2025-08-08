<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.Map" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đặt hàng thành công</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link rel="stylesheet" href="admin/admin.css">
    <style>
        body { 
            font-family: 'Arial', sans-serif; 
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            margin: 0;
            padding: 0;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .thankyou-container { 
            max-width: 600px; 
            background: #fff; 
            border-radius: 20px; 
            box-shadow: 0 20px 40px rgba(0,0,0,0.1); 
            padding: 40px; 
            text-align: center;
            animation: slideIn 0.6s ease-out;
        }
        @keyframes slideIn {
            from { transform: translateY(-50px); opacity: 0; }
            to { transform: translateY(0); opacity: 1; }
        }
        .success-icon {
            font-size: 80px;
            color: #28a745;
            margin-bottom: 20px;
        }
        h2 { 
            color: #333; 
            margin-bottom: 20px; 
            font-size: 2.2em;
        }
        .message { 
            color: #666; 
            font-size: 1.1em; 
            line-height: 1.6;
            margin-bottom: 30px;
        }
        .order-info {
            background: #f8f9fa;
            border-radius: 12px;
            padding: 20px;
            margin: 20px 0;
            border-left: 4px solid #28a745;
        }
        .order-id {
            font-size: 1.3em;
            font-weight: bold;
            color: #28a745;
            margin-bottom: 10px;
        }
        .order-details {
            color: #666;
            font-size: 0.95em;
        }
        .btn-group {
            margin-top: 30px;
        }
        .btn {
            display: inline-block;
            padding: 12px 24px;
            margin: 0 10px;
            border-radius: 25px;
            text-decoration: none;
            font-weight: 600;
            transition: all 0.3s ease;
        }
        .btn-primary {
            background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
            color: #fff;
        }
        .btn-primary:hover {
            background: linear-gradient(90deg, #764ba2 0%, #667eea 100%);
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }
        .btn-secondary {
            background: #6c757d;
            color: #fff;
        }
        .btn-secondary:hover {
            background: #5a6268;
            transform: translateY(-2px);
        }
    </style>
</head>
<body>
    <div class="thankyou-container">
        <div class="success-icon">✓</div>
        <h2>Đặt hàng thành công!</h2>
        
        <div class="message">
            Cảm ơn bạn đã đặt hàng. Chúng tôi sẽ xử lý đơn hàng của bạn và liên hệ để giao hàng sớm nhất.
        </div>
        
        <% 
            String orderId = request.getParameter("orderId");
            if (orderId != null && !orderId.isEmpty()) { 
        %>
        <div class="order-info">
            <div class="order-id">
                Mã đơn hàng: #<%= orderId %>
            </div>
            <div class="order-details">
                Vui lòng lưu lại mã đơn hàng này để theo dõi trạng thái đơn hàng của bạn.
            </div>
        </div>
        <% } %>
        
        <div class="btn-group">
            <a href="home" class="btn btn-primary">
                <i class="fas fa-home"></i> Về trang chủ
            </a>
           
        </div>
    </div>
</body>
</html> 