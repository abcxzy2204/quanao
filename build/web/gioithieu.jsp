<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %> <%-- Import JSTL Core --%>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %> <%-- Import JSTL Formatting --%>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.LinkedHashMap" %>
<%@ page import="dal.ProductDAO" %>
<%@ page import="model.Product" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Giới Thiệu - Shop Thời Trang Thể Thao</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <style>
        /* CSS CHUNG */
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
                    flex-wrap: nowrap;
                }

                .logo img {
                    height: 60px;
                    filter: drop-shadow(0 2px 4px rgba(0,0,0,0.2));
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

                .checkout-btn {
                    background: linear-gradient(45deg, #667eea, #764ba2);
                    color: white;
                    border: none;
                    padding: 0.8rem 1.5rem;
                    border-radius: 25px;
                    cursor: pointer;
                    font-weight: bold;
                    transition: transform 0.3s ease;
                }

                .checkout-btn:hover {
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

                    /* Căn giữa logo trên mobile */
                    .navbar-left {
                        display: flex;
                        justify-content: center;
                        width: 100%;
                    }

                    .logo {
                        display: flex;
                        justify-content: center;
                    }

                    .navbar-cart {
                        margin-left: 0;
                        margin-top: 10px;
                    }

                    /* Ẩn cart desktop trên mobile */
                    .cart-desktop {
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
                }
                .cart-btn:hover, .cart-btn.active {
                    background: linear-gradient(90deg, #764ba2 0%, #667eea 100%);
                    color: #fff;
                    transform: scale(1.08);
                    box-shadow: 0 4px 16px rgba(102,126,234,0.15);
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
            </style>

            <!-- Hamburger Menu CSS -->
            <style>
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

            <!-- CSS cho nội dung trang -->
            <style>
                /* Container và layout */
                .container {
                    max-width: 1200px;
                    margin: 0 auto;
                    padding: 0 2rem;
                }

                .section {
                    padding: 4rem 0;
                    margin-bottom: 2rem;
                }

                .section-title {
                    text-align: center;
                    font-size: 2.5rem;
                    margin-bottom: 3rem;
                    color: white;
                    text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
                    position: relative;
                }

                .section-title::after {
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

                /* Hero Section */
                .hero-section {
                    position: relative;
                    height: 70vh;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    text-align: center;
                    color: white;
                    overflow: hidden;
                    background: url('<%= request.getContextPath() %>/thumb/about-banner.jpg') no-repeat center center/cover;
                    box-shadow: 0 10px 30px rgba(0,0,0,0.2);
                    border-radius: 0 0 25px 25px;
                }
                
                .hero-section::before {
                    content: '';
                    position: absolute;
                    top: 0;
                    left: 0;
                    right: 0;
                    bottom: 0;
                    background: rgba(0,0,0,0.4);
                    z-index: 1;
                }

                .hero-content {
                    z-index: 2;
                    max-width: 800px;
                    padding: 0 2rem;
                }

                .hero-content h1 {
                    font-size: 3.5rem;
                    margin-bottom: 1rem;
                    text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
                    animation: fadeInUp 1s ease;
                }

                .hero-content p {
                    font-size: 1.3rem;
                    margin-bottom: 2rem;
                    text-shadow: 1px 1px 2px rgba(0,0,0,0.3);
                    animation: fadeInUp 1s ease 0.3s both;
                }

                .hero-btn {
                    display: inline-block;
                    background: rgba(255, 255, 255, 0.2);
                    color: white;
                    padding: 1rem 2rem;
                    border-radius: 30px;
                    text-decoration: none;
                    font-weight: bold;
                    backdrop-filter: blur(10px);
                    border: 2px solid rgba(255, 255, 255, 0.3);
                    transition: all 0.3s ease;
                    animation: fadeInUp 1s ease 0.6s both;
                }

                .hero-btn:hover {
                    background: rgba(255, 255, 255, 0.3);
                    transform: translateY(-3px);
                    box-shadow: 0 10px 30px rgba(0,0,0,0.2);
                }

                /* About Cards */
                .about-cards {
                    display: grid;
                    grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
                    gap: 2rem;
                    margin-bottom: 4rem;
                }

                .about-card {
                    background: rgba(255, 255, 255, 0.95);
                    backdrop-filter: blur(10px);
                    border-radius: 20px;
                    padding: 2rem;
                    box-shadow: 0 10px 30px rgba(0,0,0,0.1);
                    transition: all 0.3s ease;
                    position: relative;
                    overflow: hidden;
                }

                .about-card::before {
                    content: '';
                    position: absolute;
                    top: 0;
                    left: 0;
                    right: 0;
                    height: 4px;
                    background: linear-gradient(45deg, #667eea, #764ba2);
                }

                .about-card:hover {
                    transform: translateY(-10px);
                    box-shadow: 0 20px 40px rgba(0,0,0,0.2);
                }

                .card-icon {
                    font-size: 3rem;
                    color: #667eea;
                    margin-bottom: 1rem;
                    display: block;
                }

                .card-title {
                    font-size: 1.5rem;
                    font-weight: bold;
                    margin-bottom: 1rem;
                    color: #333;
                }

                .card-text {
                    color: #666;
                    line-height: 1.8;
                }

                /* Stats Section */
                .stats-section {
                    background: rgba(255, 255, 255, 0.1);
                    backdrop-filter: blur(10px);
                    border-radius: 20px;
                    padding: 3rem;
                    margin: 4rem 0;
                }

                .stats-grid {
                    display: grid;
                    grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
                    gap: 2rem;
                    text-align: center;
                }

                .stat-item {
                    color: white;
                }

                .stat-number {
                    font-size: 3rem;
                    font-weight: bold;
                    display: block;
                    margin-bottom: 0.5rem;
                    text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
                }

                .stat-label {
                    font-size: 1.1rem;
                    text-shadow: 1px 1px 2px rgba(0,0,0,0.3);
                }

                /* Team Grid */
                .team-grid {
                    display: grid;
                    grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
                    gap: 2rem;
                }

                .team-member {
                    background: rgba(255, 255, 255, 0.95);
                    backdrop-filter: blur(10px);
                    border-radius: 20px;
                    padding: 2rem;
                    text-align: center;
                    box-shadow: 0 10px 30px rgba(0,0,0,0.1);
                    transition: all 0.3s ease;
                    position: relative;
                    overflow: hidden;
                }

                .team-member::before {
                    content: '';
                    position: absolute;
                    top: 0;
                    left: 0;
                    right: 0;
                    height: 4px;
                    background: linear-gradient(45deg, #667eea, #764ba2);
                }

                .team-member:hover {
                    transform: translateY(-10px);
                    box-shadow: 0 20px 40px rgba(0,0,0,0.2);
                }

                .member-avatar {
                    width: 120px;
                    height: 120px;
                    border-radius: 50%;
                    background: linear-gradient(45deg, #667eea, #764ba2);
                    margin: 0 auto 1rem;
                    display: flex;
                    align-items: center;
                    justify-content: center;
                    font-size: 3rem;
                    color: white;
                    box-shadow: 0 5px 15px rgba(0,0,0,0.2);
                }

                .member-name {
                    font-size: 1.3rem;
                    font-weight: bold;
                    margin-bottom: 0.5rem;
                    color: #333;
                }

                .member-role {
                    color: #667eea;
                    font-weight: 600;
                    margin-bottom: 1rem;
                }

                .member-desc {
                    color: #666;
                    font-size: 0.9rem;
                    line-height: 1.6;
                }

                /* Values Grid */
                .values-grid {
                    display: grid;
                    grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
                    gap: 2rem;
                }

                .value-item {
                    background: rgba(255, 255, 255, 0.95);
                    backdrop-filter: blur(10px);
                    border-radius: 20px;
                    padding: 2rem;
                    text-align: center;
                    box-shadow: 0 10px 30px rgba(0,0,0,0.1);
                    transition: all 0.3s ease;
                    position: relative;
                    overflow: hidden;
                }

                .value-item::before {
                    content: '';
                    position: absolute;
                    top: 0;
                    left: 0;
                    right: 0;
                    height: 4px;
                    background: linear-gradient(45deg, #667eea, #764ba2);
                }

                .value-item:hover {
                    transform: translateY(-5px);
                    box-shadow: 0 15px 35px rgba(0,0,0,0.15);
                }

                .value-icon {
                    font-size: 2.5rem;
                    color: #667eea;
                    margin-bottom: 1rem;
                }

                .value-title {
                    font-size: 1.3rem;
                    font-weight: bold;
                    margin-bottom: 1rem;
                    color: #333;
                }

                .value-desc {
                    color: #666;
                    line-height: 1.7;
                }

                /* Timeline */
                .timeline {
                    position: relative;
                    max-width: 800px;
                    margin: 0 auto;
                }

                .timeline::after {
                    content: '';
                    position: absolute;
                    width: 4px;
                    background: linear-gradient(to bottom, #667eea, #764ba2);
                    top: 0;
                    bottom: 0;
                    left: 50%;
                    margin-left: -2px;
                    border-radius: 2px;
                }

                .timeline-item {
                    padding: 10px 40px;
                    position: relative;
                    background-color: inherit;
                    width: 50%;
                }

                .timeline-item::after {
                    content: '';
                    position: absolute;
                    width: 20px;
                    height: 20px;
                    right: -10px;
                    background: #667eea;
                    border: 4px solid white;
                    top: 15px;
                    border-radius: 50%;
                    z-index: 1;
                    box-shadow: 0 2px 10px rgba(0,0,0,0.2);
                }

                .timeline-item:nth-child(even) {
                    left: 50%;
                }

                .timeline-item:nth-child(even)::after {
                    left: -10px;
                }

                .timeline-content {
                    padding: 1.5rem;
                    background: rgba(255, 255, 255, 0.95);
                    backdrop-filter: blur(10px);
                    position: relative;
                    border-radius: 15px;
                    box-shadow: 0 5px 20px rgba(0,0,0,0.1);
                }

                .timeline-year {
                    color: #667eea;
                    font-weight: bold;
                    font-size: 1.1rem;
                    margin-bottom: 0.5rem;
                }

                .timeline-title {
                    font-weight: bold;
                    margin-bottom: 0.5rem;
                    color: #333;
                }

                .timeline-desc {
                    color: #666;
                    font-size: 0.9rem;
                    line-height: 1.7;
                }

                /* Footer */
                .footer {
                    background: linear-gradient(135deg, #2c3e50 0%, #34495e 100%);
                    color: white;
                    padding: 3rem 0 1rem;
                    margin-top: 4rem;
                }

                .footer-row {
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
                @keyframes fadeInUp {
                    from {
                        opacity: 0;
                        transform: translateY(30px);
                    }
                    to {
                        opacity: 1;
                        transform: translateY(0);
                    }
                }

                .fade-in {
                    opacity: 0;
                    transform: translateY(30px);
                    transition: all 0.6s ease;
                }

                .fade-in.visible {
                    opacity: 1;
                    transform: translateY(0);
                }

                /* Responsive Design */
                @media (max-width: 992px) {
                    .navbar-container {
                        flex-direction: row;
                        justify-content: space-between;
                        align-items: center;
                        flex-wrap: nowrap;
                        padding: 0 1rem;
                    }
                    .navbar-left {
                        margin-right: auto;
                    }
                    .navbar-center, .navbar-right {
                        display: none;
                    }
                }

                @media (max-width: 768px) {
                    .hero-content h1 {
                        font-size: 2.5rem;
                    }
                    .hero-content p {
                        font-size: 1.1rem;
                    }
                    .section-title {
                        font-size: 2rem;
                    }
                    .about-cards, .values-grid, .team-grid {
                        grid-template-columns: 1fr;
                    }
                    .stats-grid {
                        grid-template-columns: 1fr;
                    }
                    .stat-number {
                        font-size: 2.5rem;
                    }
                    .timeline-item {
                        width: 100%;
                        padding-left: 0;
                        padding-right: 0;
                    }
                    .timeline-item::after {
                        left: 20px;
                    }
                    .timeline-item:nth-child(even) {
                        left: 0%;
                    }
                    .timeline-item:nth-child(even)::after {
                        left: 20px;
                    }
                    .timeline::after {
                        left: 20px;
                    }
                    .timeline-content {
                        margin-left: 30px;
                    }

                    /* Căn giữa logo trên mobile */
                    .navbar-left {
                        display: flex;
                        justify-content: center;
                        width: 100%;
                    }

                    .logo {
                        display: flex;
                        justify-content: center;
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
                                    <input type="text" placeholder="Tìm kiếm sản phẩm...">
                                    <button><i class="fas fa-search" style="color: white;"></i></button>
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

        <section class="hero-section">
            <div class="hero-content">
                <h1><i class="fas fa-store"></i> Về Chúng Tôi</h1>
                <p>Nơi đam mê thể thao và phong cách gặp nhau - Mang đến cho bạn những sản phẩm chất lượng nhất</p>
                <a href="#about" class="hero-btn" id="exploreBtn">
                    <i class="fas fa-arrow-down"></i> Khám Phá Ngay
                </a>
            </div>
        </section>

        <div class="container">
            <section id="about" class="section fade-in">
                <h2 class="section-title">Câu Chuyện Của Chúng Tôi</h2>
                <div class="about-cards">
                    <div class="about-card">
                        <i class="fas fa-rocket card-icon"></i>
                        <h3 class="card-title">Sứ Mệnh</h3>
                        <p class="card-text">
                            Chúng tôi cam kết mang đến những sản phẩm thời trang thể thao chất lượng cao,
                            giúp khách hàng thể hiện phong cách và đam mê của mình một cách tự tin nhất.
                        </p>
                    </div>
                    <div class="about-card">
                        <i class="fas fa-eye card-icon"></i>
                        <h3 class="card-title">Tầm Nhìn</h3>
                        <p class="card-text">
                            Trở thành thương hiệu thời trang thể thao hàng đầu Việt Nam,
                            được khách hàng tin tưởng và lựa chọn cho mọi hoạt động thể thao và sinh hoạt hàng ngày.
                        </p>
                    </div>
                    <div class="about-card">
                        <i class="fas fa-heart card-icon"></i>
                        <h3 class="card-title">Giá Trị Cốt Lõi</h3>
                        <p class="card-text">
                            Chất lượng - Uy tín - Phong cách. Chúng tôi luôn đặt khách hàng làm trung tâm,
                            không ngừng cải tiến để mang lại trải nghiệm mua sắm tuyệt vời nhất.
                        </p>
                    </div>
                </div>
            </section>

            <script>
                // Smooth scroll to about section and reveal fade-in sections
                document.getElementById('exploreBtn').addEventListener('click', function(event) {
                    event.preventDefault();
                    const aboutSection = document.getElementById('about');
                    aboutSection.scrollIntoView({ behavior: 'smooth' });
                    // Add visible class to fade-in sections to show content
                    const fadeIns = document.querySelectorAll('.fade-in');
                    fadeIns.forEach(section => {
                        section.classList.add('visible');
                    });
                });

                // Optional: Reveal fade-in sections on scroll
                window.addEventListener('scroll', () => {
                    const fadeIns = document.querySelectorAll('.fade-in');
                    fadeIns.forEach(section => {
                        const rect = section.getBoundingClientRect();
                        if (rect.top < window.innerHeight - 100) {
                            section.classList.add('visible');
                        }
                    });
                });

                // Counter animation for stats section
                function animateCounter(obj, start, end, duration) {
                    let startTimestamp = null;
                    const step = (timestamp) => {
                        if (!startTimestamp) startTimestamp = timestamp;
                        const progress = Math.min((timestamp - startTimestamp) / duration, 1);
                        obj.innerHTML = Math.floor(progress * (end - start) + start);
                        if (progress < 1) {
                            window.requestAnimationFrame(step);
                        }
                    };
                    window.requestAnimationFrame(step);
                }

                const statsSection = document.querySelector('.stats-section');
                let countersAnimated = false;

                function checkAndAnimateCounters() {
                    if (statsSection && !countersAnimated) {
                        const rect = statsSection.getBoundingClientRect();
                        if (rect.top < window.innerHeight && rect.bottom > 0) {
                            document.querySelectorAll('.stat-number').forEach(span => {
                                const target = parseInt(span.dataset.target);
                                animateCounter(span, 0, target, 2000); // 2000ms = 2 seconds
                            });
                            countersAnimated = true; // Prevent re-animation
                        }
                    }
                }

                window.addEventListener('scroll', checkAndAnimateCounters);
                window.addEventListener('load', checkAndAnimateCounters); // Check on load too
                
                // Function to toggle cart panel
                function toggleCartPanel() {
                    var panel = document.getElementById('cart-panel');
                    if (panel.classList.contains('hidden')) {
                        panel.classList.remove('hidden');
                    } else {
                        panel.classList.add('hidden');
                    }
                }
            </script>

            <section class="section fade-in">
                <div class="stats-section">
                    <div class="stats-grid">
                        <div class="stat-item">
                            <span class="stat-number" data-target="50000">239</span>
                            <span class="stat-label">Khách Hàng Hài Lòng</span>
                        </div>
                        <div class="stat-item">
                            <span class="stat-number" data-target="1000">20</span>
                            <span class="stat-label">Sản Phẩm Chính Hãng</span>
                        </div>
                        <div class="stat-item">
                            <span class="stat-number" data-target="5">10</span>
                            <span class="stat-label">Năm Kinh Nghiệm</span>
                        </div>
                        <div class="stat-item">
                            <span class="stat-number" data-target="24">18</span>
                            <span class="stat-label">Hỗ Trợ 24/7</span>
                        </div>
                    </div>
                </div>
            </section>

            <section class="section fade-in">
                <h2 class="section-title">Giá Trị Cam Kết</h2>
                <div class="values-grid">
                    <div class="value-item">
                        <i class="fas fa-certificate value-icon"></i>
                        <h3 class="value-title">Chính Hãng 100%</h3>
                        <p class="value-desc">
                            Tất cả sản phẩm đều được nhập khẩu chính hãng từ các thương hiệu uy tín như Nike, Adidas, Jordan với đầy đủ tem nhãn và bảo hành.
                        </p>
                    </div>
                    <div class="value-item">
                        <i class="fas fa-shipping-fast value-icon"></i>
                        <h3 class="value-title">Giao Hàng Nhanh</h3>
                        <p class="value-desc">
                            Cam kết giao hàng trong 24-48h tại khu vực nội thành và 2-3 ngày toàn quốc. Đóng gói cẩn thận, bảo đảm sản phẩm nguyên vẹn.
                        </p>
                    </div>
                    <div class="value-item">
                        <i class="fas fa-undo-alt value-icon"></i>
                        <h3 class="value-title">Đổi Trả Dễ Dàng</h3>
                        <p class="value-desc">
                            Chính sách đổi trả linh hoạt trong 7 ngày nếu sản phẩm chưa qua sử dụng. Hỗ trợ đổi size, màu sắc theo yêu cầu khách hàng.
                        </p>
                    </div>
                    <div class="value-item">
                        <i class="fas fa-headset value-icon"></i>
                        <h3 class="value-title">Hỗ Trợ 24/7</h3>
                        <p class="value-desc">
                            Đội ngũ tư vấn chuyên nghiệp, nhiệt tình sẵn sàng hỗ trợ khách hàng mọi lúc mọi nơi qua hotline và các kênh online.
                        </p>
                    </div>
                    <div class="value-item">
                        <i class="fas fa-tags value-icon"></i>
                        <h3 class="value-title">Giá Cả Hợp Lý</h3>
                        <p class="value-desc">
                            Cam kết giá cả cạnh tranh nhất thị trường. Thường xuyên có các chương trình khuyến mãi và ưu đãi đặc biệt cho khách hàng thân thiết.
                        </p>
                    </div>
                    <div class="value-item">
                        <i class="fas fa-star value-icon"></i>
                        <h3 class="value-title">Chất Lượng Cao</h3>
                        <p class="value-desc">
                            Tuyển chọn kỹ càng từng sản phẩm, đảm bảo chất liệu cao cấp, bền đẹp, phù hợp với khí hậu và thói quen sử dụng của người Việt.
                        </p>
                    </div>
                </div>
            </section>

            <section class="section fade-in">
                <h2 class="section-title">Đội Ngũ Của Chúng Tôi</h2>
                <div class="team-grid">
                    <div class="team-member">
                        <div class="member-avatar">
                            <i class="fas fa-user-tie"></i>
                        </div>
                        <h3 class="member-name">Nguyễn Quang Minh</h3>
                        <p class="member-role">Giám Đốc Điều Hành</p>
                        <p class="member-desc">
                            Với hơn 8 năm kinh nghiệm trong ngành thời trang ,
                            anh Quang đã xây dựng Shop từ một cửa hàng nhỏ thành thương hiệu uy tín.
                        </p>
                    </div>
                    <div class="team-member">
                        <div class="member-avatar">
                            <i class="fas fa-user-cog"></i>
                        </div>
                        <h3 class="member-name">Phạm Gia Huy</h3>
                        <p class="member-role">Trưởng Phòng Kinh Doanh</p>
                        <p class="member-desc">
                            Chuyên gia tư vấn sản phẩm với kiến thức sâu rộng về các thương hiệu quần áo,
                            luôn mang đến lời khuyên tốt nhất cho khách hàng.
                        </p>
                    </div>
                    <div class="team-member">
                        <div class="member-avatar">
                            <i class="fas fa-user-friends"></i>
                        </div>
                        <h3 class="member-name">Trần Hoàng Nhật Duy</h3>
                        <p class="member-role">Trưởng Phòng CSKH</p>
                        <p class="member-desc">
                            Đảm bảo mọi khách hàng đều được phục vụ tận tâm và chuyên nghiệp,
                            xử lý mọi vấn đề một cách nhanh chóng và hiệu quả.
                        </p>
                    </div>
                </div>
            </section>

            <section class="section fade-in">
                <h2 class="section-title">Lịch Sử Phát Triển</h2>
                <div class="timeline">
                    <div class="timeline-item">
                        <div class="timeline-content">
                            <div class="timeline-year">2019</div>
                            <h3 class="timeline-title">Khởi Nghiệp</h3>
                            <p class="timeline-desc">
                                Shop được thành lập với cửa hàng đầu tiên tại 68 Nguyễn Chí Thanh, Hà Nội.
                                Bắt đầu với 50 sản phẩm từ các thương hiệu nổi tiếng.
                            </p>
                        </div>
                    </div>
                    <div class="timeline-item">
                        <div class="timeline-content">
                            <div class="timeline-year">2020</div>
                            <h3 class="timeline-title">Mở Rộng Online</h3>
                            <p class="timeline-desc">
                                Ra mắt website bán hàng online, mở rộng thị trường ra toàn quốc.
                                Đạt 1000+ khách hàng trong năm đầu tiên.
                            </p>
                        </div>
                    </div>
                    <div class="timeline-item">
                        <div class="timeline-content">
                            <div class="timeline-year">2021</div>
                            <h3 class="timeline-title">Đối Tác Chính Thức</h3>
                            <p class="timeline-desc">
                                Trở thành đối tác phân phối chính thức của Nike và Adidas tại Việt Nam.
                                Khai trương cửa hàng thứ 2 tại HCM .
                            </p>
                        </div>
                    </div>
                    <div class="timeline-item">
                        <div class="timeline-content">
                            <div class="timeline-year">2022</div>
                            <h3 class="timeline-title">Mở Rộng Chuỗi</h3>
                            <p class="timeline-desc">
                                Phát triển thành chuỗi 5 cửa hàng tại các thành phố lớn.
                                Đạt 20,000+
                            </p>
                        </div>
                    </div>
                </div>
            </section>
        </div>

        <div class="footer">
            <div class="container">
                <div class="footer-row">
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
            // Thêm JS để toggle menu responsive
            // XÓA đoạn sau:
            // const hamburgerBtn = document.getElementById('hamburger-toggle');
            // const menuList = document.querySelector('.menu-list');
            // ...
            // ...
            // hamburgerBtn.addEventListener('click', () => {
            //     menuList.classList.toggle('active');
            // });

          

            window.addEventListener('resize', checkWindowSize);
            window.addEventListener('load', checkWindowSize);
        </script>
    </body>
    </html>