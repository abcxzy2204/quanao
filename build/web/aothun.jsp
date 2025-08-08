<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.LinkedHashMap" %>
<%@ page import="dal.ProductDAO" %>
<%@ page import="model.Product" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%
String priceFilter = request.getParameter("price");
List<Product> allProducts = (List<Product>) request.getAttribute("productList");
List<Product> filteredProducts = new ArrayList<>();
if (allProducts != null) {
    for (Product p : allProducts) {
        if ("under100".equals(priceFilter) && p.getGia() < 100000) {
            filteredProducts.add(p);
        } else if ("100-500".equals(priceFilter) && p.getGia() >= 100000 && p.getGia() <= 500000) {
            filteredProducts.add(p);
        } else if ("500-1000".equals(priceFilter) && p.getGia() > 500000 && p.getGia() <= 1000000) {
            filteredProducts.add(p);
        } else if ("over1000".equals(priceFilter) && p.getGia() > 1000000) {
            filteredProducts.add(p);
        } else if (priceFilter == null || priceFilter.isEmpty() || "all".equals(priceFilter)) {
            filteredProducts.add(p); // Không lọc, lấy tất cả
        }
    }
}
request.setAttribute("filteredProducts", filteredProducts);
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Áo Thun</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
   <style>
        /* CSS nhúng trực tiếp trong JSP để bạn dễ dàng nhìn thấy,
           bạn có thể giữ nguyên nó trong file trangchu.css của bạn */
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

        /* Navbar Cart Container */
        .navbar-cart {
            display: flex;
            align-items: center;
            margin-left: 20px;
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

        /* Banner Styles */
        .anh1 {
            position: relative;
            max-width: 1200px;
            margin: 2rem auto;
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 10px 40px rgba(0,0,0,0.2);
            width: 100%;
        }

        #banner-img {
            width: 100%;
            height: 400px;
            object-fit: cover;
            transition: opacity 0.5s ease;
        }

        .banner-btn {
            position: absolute;
            top: 50%;
            transform: translateY(-50%);
            background: rgba(255,255,255,0.9);
            border: none;
            padding: 1rem;
            border-radius: 50%;
            cursor: pointer;
            font-size: 1.2rem;
            color: #333;
            transition: all 0.3s ease;
            backdrop-filter: blur(5px);
        }

        .banner-btn:hover {
            background: rgba(255,255,255,1);
            transform: translateY(-50%) scale(1.1);
        }

        .banner-btn.left {
            left: 20px;
        }

        .banner-btn.right {
            right: 20px;
        }

        #banner-img {
            width: 100%;
            height: 400px;
            object-fit: cover;
            transition: opacity 0.5s ease;
        }

        .banner-btn {
            position: absolute;
            top: 50%;
            transform: translateY(-50%);
            background: rgba(255,255,255,0.9);
            border: none;
            padding: 1rem;
            border-radius: 50%;
            cursor: pointer;
            font-size: 1.2rem;
            color: #333;
            transition: all 0.3s ease;
            backdrop-filter: blur(5px);
        }

        .banner-btn:hover {
            background: rgba(255,255,255,1);
            transform: translateY(-50%) scale(1.1);
        }

        .banner-btn.left {
            left: 20px;
        }

        .banner-btn.right {
            right: 20px;
        }

        /* Content Container */
        #wrapper {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 2rem;
        }

        .content h3 {
            text-align: center;
            font-size: 2.5rem;
            margin: 3rem 0;
            color: white;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
            position: relative;
        }

        .content h3::after {
            content: '';
            position: absolute;
            bottom: -10px;
            left: 50%;
            transform: translateX(-50%);
            width: 100px;
            height: 4px;
            background: linear-gradient(45deg, #667eea, #764ba2);
            border-radius: 2px;
        }

        /* Product Grid */
        .sanpham {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 2rem;
            list-style: none;
            padding: 2rem 0;
        }

        .sanpham > li > div {
            background: white;
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
            transition: all 0.3s ease;
            height: 100%;
        }

        .sanpham > li > div:hover {
            transform: translateY(-10px);
            box-shadow: 0 20px 40px rgba(0,0,0,0.2);
        }

        .top {
            position: relative;
            overflow: hidden;
        }

        .thumb img {
            width: 100%;
            height: 250px;
            object-fit: cover;
            transition: transform 0.3s ease;
        }

        .top:hover .thumb img {
            transform: scale(1.1);
        }

        .buy-now {
            position: absolute;
            bottom: 20px;
            right: 20px;
            background: linear-gradient(45deg, #667eea, #764ba2);
            color: white;
            padding: 0.8rem 1.5rem;
            border-radius: 25px;
            text-decoration: none;
            font-weight: bold;
            transform: translateY(100px);
            transition: all 0.3s ease;
            box-shadow: 0 4px 15px rgba(0,0,0,0.2);
        }

        .top:hover .buy-now {
            transform: translateY(0);
        }

        .buy-now:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(0,0,0,0.3);
        }

        .info {
            padding: 1.5rem;
        }

        .nameitem {
            text-decoration: none;
            color: #333;
            font-weight: 600;
            font-size: 1.1rem;
            line-height: 1.4;
            display: block;
            margin-bottom: 1rem;
            transition: color 0.3s ease;
        }

        .nameitem:hover {
            color: #667eea;
        }

        .money {
            font-size: 1.3rem;
            font-weight: bold;
            color: #ff4757;
            text-shadow: 1px 1px 2px rgba(0,0,0,0.1);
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

        /* Animations */
        .fade-banner {
            opacity: 1;
        }

        .fade-out {
            opacity: 0;
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .navbar {
                padding: 1rem;
            }

            .navbar-container {
                flex-direction: column;
                gap: 1rem;
                flex-wrap: wrap;
            }

            .navbar-cart {
                margin-left: 0;
                margin-top: 10px;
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

            .search input {
                width: 150px;
            }

            .content h3 {
                font-size: 2rem;
            }

            .sanpham {
                grid-template-columns: 1fr;
                gap: 1.5rem;
            }

            .cart-panel {
                right: 10px;
                left: 10px;
                min-width: auto;
            }

            /* Mobile layout cho main content */
            .main-content {
                flex-direction: column !important;
                gap: 20px !important;
                padding: 0 15px !important;
            }

            /* Sidebar mobile */
            aside {
                width: 100% !important;
                min-width: auto !important;
                margin-bottom: 20px;
            }

            /* Product grid mobile */
            .sanpham {
                grid-template-columns: 1fr !important;
                gap: 15px !important;
            }

            /* Product card mobile */
            .sanpham > li > div {
                margin-bottom: 15px;
            }

            .thumb img {
                height: 200px !important;
            }

            /* Filter buttons mobile */
            .filter-btn {
                width: 100% !important;
                margin-bottom: 10px !important;
                padding: 12px 20px !important;
                font-size: 14px !important;
            }

            /* Pagination mobile */
            .pagination {
                flex-wrap: wrap !important;
                justify-content: center !important;
                gap: 5px !important;
            }

            .pagination-btn {
                padding: 8px 12px !important;
                font-size: 14px !important;
            }

            /* Footer mobile */
            .footer {
                padding: 2rem 0 1rem !important;
            }

            .row {
                grid-template-columns: 1fr !important;
                gap: 1.5rem !important;
            }

            /* Cart panel mobile */
            .cart-panel {
                position: fixed !important;
                top: 80px !important;
                right: 10px !important;
                left: 10px !important;
                width: auto !important;
                max-height: 60vh !important;
            }
        }

        /* Tablet responsive */
        @media (max-width: 1024px) and (min-width: 769px) {
            .main-content {
                gap: 20px !important;
                padding: 0 20px !important;
            }

            aside {
                width: 220px !important;
                min-width: 200px !important;
            }

            .sanpham {
                grid-template-columns: repeat(2, 1fr) !important;
                gap: 20px !important;
            }
        }

        /* Small mobile devices */
        @media (max-width: 480px) {
            .navbar {
                padding: 0.5rem !important;
            }

            .logo img {
                height: 50px !important;
            }

            .main-content {
                padding: 0 10px !important;
                gap: 15px !important;
            }

            .filter-btn {
                padding: 10px 16px !important;
                font-size: 13px !important;
            }

            .thumb img {
                height: 180px !important;
            }

            .info {
                padding: 1rem !important;
            }

            .nameitem {
                font-size: 1rem !important;
            }

            .money {
                font-size: 1.1rem !important;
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

        #wrapper {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 2rem;
        }
        /* Thêm CSS cho nút bộ lọc */
        .filter-btn {
            background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
            color: #fff;
            border: none;
            border-radius: 25px;
            padding: 10px 24px;
            font-size: 1.08rem;
            font-weight: 500;
            cursor: pointer;
            box-shadow: 0 2px 8px rgba(118,75,162,0.08);
            transition: background 0.2s, color 0.2s, transform 0.2s;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .filter-btn:hover, .filter-btn.active {
            background: linear-gradient(90deg, #764ba2 0%, #667eea 100%);
            color: #fff;
            transform: translateY(-2px) scale(1.04);
            box-shadow: 0 4px 16px rgba(102,126,234,0.15);
        }
        /* Phân trang */
        .pagination-btn:hover, .pagination-btn.active {
            background: linear-gradient(45deg, #667eea, #764ba2) !important;
            color: #fff !important;
            border-color: #667eea !important;
        }
        .cart-btn {
            background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
            color: #fff;
            border: none;
            border-radius: 50%;
            width: 44px;
            height: 44px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.3em;
            position: absolute;
            bottom: 20px;
            left: 20px;
            box-shadow: 0 2px 8px rgba(118,75,162,0.08);
            transition: background 0.2s, color 0.2s, transform 0.2s;
            z-index: 2;
            cursor: pointer;
        }
        .cart-btn:hover, .cart-btn.active {
            background: linear-gradient(90deg, #764ba2 0%, #667eea 100%);
            color: #fff;
            transform: scale(1.08);
            box-shadow: 0 4px 16px rgba(102,126,234,0.15);
        }

        /* Mobile touch improvements */
        @media (max-width: 768px) {
            .cart-btn {
                width: 48px !important;
                height: 48px !important;
                font-size: 1.4em !important;
                bottom: 15px !important;
                left: 15px !important;
            }

            .buy-now {
                padding: 12px 20px !important;
                font-size: 14px !important;
                border-radius: 20px !important;
            }

            .top:hover .buy-now {
                transform: translateY(0) !important;
            }

            .top .buy-now {
                transform: translateY(0) !important;
                opacity: 1 !important;
            }
        }

        /* Hamburger Menu Styles */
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
                                        <input type="text" name="q" placeholder="Tìm kiếm sản phẩm..." required>
                                        <button type="submit"><i class="fas fa-search" style="color: white;"></i></button>
                                    </form>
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

    <div id="wrapper">
        <div class="content">
            <h3>Áo thun</h3>
        </div>


    <!-- BẮT ĐẦU: Giao diện sản phẩm + bộ lọc -->
    <div class="main-content" style="max-width: 1200px; margin: 40px auto; display: flex; gap: 32px; padding: 0 20px;">
        <!-- Sidebar Bộ lọc -->
        <aside style="width: 260px; background: #fff; border-radius: 16px; box-shadow: 0 2px 12px rgba(0,0,0,0.07); padding: 24px 20px; min-width: 220px; flex-shrink: 0;">
            <h2 style="font-size: 1.5rem; margin-bottom: 24px; display: flex; align-items: center; gap: 8px; color: #764ba2;">
                <i class="fas fa-filter"></i> Bộ lọc giá tiền
            </h2>
            <div style="margin-bottom: 32px;">
                <div style="display: flex; flex-direction: column; gap: 14px;">
                    <form method="get" action="aothun" style="margin:0;">
                      <input type="hidden" name="price" value="under100">
                      <button type="submit" class="filter-btn"><i class="fas fa-money-bill-wave"></i> Dưới 100k</button>
                    </form>
                    <form method="get" action="aothun" style="margin:0;">
                      <input type="hidden" name="price" value="100-500">
                      <button type="submit" class="filter-btn"><i class="fas fa-money-bill-wave"></i> 100k - 500k</button>
                    </form>
                    <form method="get" action="aothun" style="margin:0;">
                      <input type="hidden" name="price" value="500-1000">
                      <button type="submit" class="filter-btn"><i class="fas fa-money-bill-wave"></i> 500k - 1 triệu</button>
                    </form>
                    <form method="get" action="aothun" style="margin:0;">
                      <input type="hidden" name="price" value="over1000">
                      <button type="submit" class="filter-btn"><i class="fas fa-money-bill-wave"></i> Trên 1 triệu</button>
                    </form>
                    <form method="get" action="aothun" style="margin:0;">
                      <input type="hidden" name="price" value="all">
                      <button type="submit" class="filter-btn"><i class="fas fa-money-bill-wave"></i> Tất cả</button>
                    </form>
                </div>
            </div>
        </aside>

        <!-- Danh sách sản phẩm -->
        <section style="flex: 1;">
           
            <ul class="sanpham" style="grid-template-columns: repeat(3, 1fr); gap: 20px;">
                <%-- Lặp qua filteredProducts thay vì productList --%>
                <c:forEach var="product" items="${filteredProducts}">
                    <li>
                        <div>
                            <div class="top">
                                <div class="thumb">
                                    <img src="${product.imageUrl}" alt="${product.tenSanPham}">
                                </div>
                                <a href="product-detail?id=${product.id}" class="buy-now">Mua ngay</a>
                                <form action="cart" method="post" style="position:relative;z-index:2;">
                                     <input type="hidden" name="productId" value="${product.id}">
                                    <input type="hidden" name="quantity" value="1">
                                    <button type="submit" class="cart-btn" title="Thêm vào giỏ hàng"><i class="fas fa-cart-plus"></i></button>
                                </form>
                            </div>
                            <div class="info">
                                <a href="product-detail?id=${product.id}" class="nameitem">${product.tenSanPham}</a>
                                <div class="money">
                                    <fmt:formatNumber value="${product.gia}" type="currency" currencySymbol="đ"/>
                                </div>
                            </div>
                        </div>
                    </li>
                </c:forEach>
            </ul>
            <!-- PHÂN TRANG -->
            <nav class="pagination-container" style="display: flex; justify-content: center; margin: 32px 0 0 0;">
                <ul class="pagination" style="display: flex; gap: 8px; list-style: none;">
                    <li><a href="#" class="pagination-btn" style="padding: 8px 14px; border-radius: 6px; border: 1px solid #ddd; background: #f5f5f5; color: #333; text-decoration: none;">&laquo;</a></li>
                    <li><a href="#" class="pagination-btn active" style="padding: 8px 14px; border-radius: 6px; border: 1px solid #667eea; background: linear-gradient(45deg, #667eea, #764ba2); color: #fff; text-decoration: none;">1</a></li>
                    <li><a href="#" class="pagination-btn" style="padding: 8px 14px; border-radius: 6px; border: 1px solid #ddd; background: #f5f5f5; color: #333; text-decoration: none;">2</a></li>
                    <li><a href="#" class="pagination-btn" style="padding: 8px 14px; border-radius: 6px; border: 1px solid #ddd; background: #f5f5f5; color: #333; text-decoration: none;">3</a></li>
                    <li><a href="#" class="pagination-btn" style="padding: 8px 14px; border-radius: 6px; border: 1px solid #ddd; background: #f5f5f5; color: #333; text-decoration: none;">&raquo;</a></li>
                </ul>
            </nav>
        </section>
    </div>
    <!-- KẾT THÚC: Giao diện sản phẩm + bộ lọc -->
</div>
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

    <div id="cart-panel" class="cart-panel hidden">
        <h3><i class="fas fa-shopping-cart"></i> Giỏ hàng</h3>
        <button class="close-cart-btn" onclick="toggleCartPanel()">Đóng</button>
        <c:choose>
            <c:when test="${not empty sessionScope.cart}">
                <ul class="cart-items">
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
                <a href="cart.jsp" class="checkout-btn" style="width:100%;display:block;text-align:center;margin-top:12px;">Xem chi tiết & Thanh toán</a>
            </c:when>
            <c:otherwise>
                <div style="text-align:center;color:#888;margin:24px 0;">Giỏ hàng của bạn đang trống.</div>
            </c:otherwise>
        </c:choose>
    </div>

    <script>
        // Function to toggle cart panel
        function toggleCartPanel() {
            var panel = document.getElementById('cart-panel');
            if (panel.classList.contains('hidden')) {
                panel.classList.remove('hidden');
            } else {
                panel.classList.add('hidden');
            }
        }

        // Thêm JS để toggle menu responsive
        window.addEventListener('resize', checkWindowSize);
        window.addEventListener('load', checkWindowSize);
        
        function checkWindowSize() {
            // Logic để kiểm tra kích thước màn hình nếu cần
        }
    </script>
</body>
</html> 