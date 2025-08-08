<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.YearMonth" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="model.Product" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<%-- SCRIPTLET NÀY ĐẢM BẢO NẰM Ở ĐẦU FILE VÀ ĐÚNG --%>
<%
    HttpSession currentSession = request.getSession(false);
    if (currentSession == null || currentSession.getAttribute("isAdmin") == null || !(Boolean)currentSession.getAttribute("isAdmin")) {
        response.sendRedirect(request.getContextPath() + "/taikhoan.jsp?error=Bạn không có quyền truy cập trang quản trị.");
        return;
    }
    String adminUsername = (String) currentSession.getAttribute("loggedInUser");
    if (adminUsername == null) { adminUsername = "Admin"; }

    // Lấy dữ liệu từ ReportServlet mới
    Double totalRevenue = (Double) request.getAttribute("totalRevenue");
    List<Map<String, Object>> monthlyRevenue = (List<Map<String, Object>>) request.getAttribute("monthlyRevenue");
    List<Map<String, Object>> productStats = (List<Map<String, Object>>) request.getAttribute("productStats");

    // Nếu không có dữ liệu từ ReportServlet, lấy trực tiếp từ database
    if (totalRevenue == null) {
        try {
            java.sql.Connection con = dal.DBContext.getConnection();
            String query = "SELECT SUM(totalAmount) as totalRevenue FROM Orders WHERE status = 'Delivered'";
            java.sql.PreparedStatement ps = con.prepareStatement(query);
            java.sql.ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                totalRevenue = rs.getDouble("totalRevenue");
            }
            con.close();
        } catch (Exception e) {
            totalRevenue = 0.0;
        }
    }
    
    if (monthlyRevenue == null) {
        monthlyRevenue = new java.util.ArrayList<>();
        try {
            java.sql.Connection con = dal.DBContext.getConnection();
            String query = "SELECT YEAR(orderDate) as year, MONTH(orderDate) as month, " +
                          "SUM(totalAmount) as revenue " +
                          "FROM Orders " +
                          "WHERE status = 'Delivered' " +
                          "GROUP BY YEAR(orderDate), MONTH(orderDate) " +
                          "ORDER BY year DESC, month DESC";
            java.sql.PreparedStatement ps = con.prepareStatement(query);
            java.sql.ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                java.util.Map<String, Object> monthData = new java.util.LinkedHashMap<>();
                monthData.put("year", rs.getInt("year"));
                monthData.put("month", rs.getInt("month"));
                monthData.put("revenue", rs.getDouble("revenue"));
                monthlyRevenue.add(monthData);
            }
            con.close();
        } catch (Exception e) {
            // Ignore error
        }
    }
    
    if (productStats == null) {
        productStats = new java.util.ArrayList<>();
        try {
            java.sql.Connection con = dal.DBContext.getConnection();
            String query = "SELECT sp.ten_san_pham as productName, sp.gia as price, sp.so_luong_ton_kho as stock " +
                          "FROM san_pham sp " +
                          "ORDER BY sp.so_luong_ton_kho ASC";
            java.sql.PreparedStatement ps = con.prepareStatement(query);
            java.sql.ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                java.util.Map<String, Object> product = new java.util.LinkedHashMap<>();
                product.put("name", rs.getString("productName"));
                product.put("price", rs.getDouble("price"));
                product.put("stock", rs.getInt("stock"));
                productStats.add(product);
            }
            con.close();
        } catch (Exception e) {
            // Ignore error
        }
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Báo cáo & Thống kê - Admin</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <style>
        /* CSS cho Navbar và Sidebar từ manageAccounts */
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

        /* Admin Layout (Wrapper, Sidebar, Content) */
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
        
        /* CHỈ GIỮ LẠI CÁC STYLE ĐẶC TRƯNG CỦA TRANG NÀY */
        .report-section {
            margin-bottom: 2rem;
            background: #fff;
            padding: 1.5rem;
            border-radius: 10px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.05);
        }
        .report-section h2 {
            margin-bottom: 1rem;
            color: #333;
            border-bottom: 1px solid #eee;
            padding-bottom: 0.5rem;
        }
        .report-section table {
            width: 100%;
            border-collapse: collapse;
        }
        .report-section table th, .report-section table td {
            padding: 10px 15px;
            border: 1px solid #ddd;
            text-align: left;
        }
        .report-section table th {
            background-color: #667eea;
            color: white;
            font-weight: bold;
        }
        .report-section .chart-container {
            width: 100%;
            max-width: 800px;
            margin: 20px auto;
        }
        
        /* Thêm styles cho doanh thu tổng */
        .total-revenue-card {
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            padding: 2rem;
            border-radius: 15px;
            text-align: center;
            margin-bottom: 2rem;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
        .total-revenue-card .value {
            font-size: 3rem;
            font-weight: bold;
            margin-bottom: 0.5rem;
        }
        .total-revenue-card .label {
            font-size: 1.2rem;
            opacity: 0.9;
        }
    </style>
</head>
<body>
      <header class="navbar">
        <div class="logo">
            <a href="<%= request.getContextPath() %>/AdminDashboardServlet">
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
                <li><a href="<%= request.getContextPath() %>/ProductManagementServlet"><i class="fas fa-boxes"></i> Quản lý Sản phẩm</a></li>
                <li><a href="<%= request.getContextPath() %>/OrderManagementServlet"><i class="fas fa-shopping-cart"></i> Quản lý Đơn hàng</a></li>
                <li><a href="<%= request.getContextPath() %>/ReportServlet" class="active"><i class="fas fa-chart-line"></i> Báo cáo & Thống kê</a></li>
            </ul>
        </aside>

        <main class="admin-content">
            <h1><i class="fas fa-chart-line"></i> Báo cáo & Thống kê</h1>

            <div class="report-section">
                <h2><i class="fas fa-chart-line"></i> Biểu đồ Doanh thu các tháng</h2>
                <div class="chart-container">
                    <canvas id="monthlyRevenueChart"></canvas>
                </div>
            </div>
        </main>
    </div>
    
    <script>
        document.addEventListener('DOMContentLoaded', function() {
            // Biểu đồ doanh thu các tháng
            const monthlyRevenueData = {
                labels: [],
                datasets: [{
                    label: 'Doanh thu (VND)',
                    data: [],
                    backgroundColor: 'rgba(102, 126, 234, 0.5)',
                    borderColor: '#667eea',
                    borderWidth: 2,
                    fill: false,
                    tension: 0.3
                }]
            };

            <% if (monthlyRevenue != null && !monthlyRevenue.isEmpty()) { %>
                <%
                    // Sắp xếp theo tháng tăng dần
                    java.util.List<Map<String, Object>> sortedMonthlyData = new java.util.ArrayList<>(monthlyRevenue);
                    sortedMonthlyData.sort((a, b) -> {
                        int yearCompare = Integer.compare((Integer) a.get("year"), (Integer) b.get("year"));
                        if (yearCompare != 0) return yearCompare;
                        return Integer.compare((Integer) a.get("month"), (Integer) b.get("month"));
                    });

                    for (Map<String, Object> monthData : sortedMonthlyData) {
                        int year = (Integer) monthData.get("year");
                        int month = (Integer) monthData.get("month");
                        double revenue = (Double) monthData.get("revenue");
                        String monthLabel = String.format("%02d/%d", month, year);
                %>
                        monthlyRevenueData.labels.push('<%= monthLabel %>');
                        monthlyRevenueData.datasets[0].data.push(<%= revenue %>);
                <%
                    }
                %>
            <% } %>

            const ctx = document.getElementById('monthlyRevenueChart').getContext('2d');
            new Chart(ctx, {
                type: 'line',
                data: monthlyRevenueData,
                options: {
                    responsive: true,
                    plugins: {
                        title: {
                            display: true,
                            text: 'Biểu đồ Doanh thu các tháng'
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            ticks: {
                                callback: function(value) {
                                    return new Intl.NumberFormat('vi-VN').format(value) + ' VNĐ';
                                }
                            }
                        }
                    }
                }
            });
        });
    </script>
    
    <style>
        /* admin.css */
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
    </style>
</body>
</html>