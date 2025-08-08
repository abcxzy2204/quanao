package com.yourpackage.filter; // Đổi 'com.yourpackage.filter' thành package của bạn

import java.io.IOException;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebFilter("/admin/*") // Áp dụng filter cho tất cả các URL trong thư mục /admin/
public class AdminAuthFilter implements Filter {

    public void init(FilterConfig fConfig) throws ServletException {
        // Khởi tạo filter
    }

    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        HttpSession session = httpRequest.getSession(false); // Không tạo session mới nếu chưa có

        // Lấy URI của request một lần để sử dụng dễ dàng hơn
        String requestURI = httpRequest.getRequestURI();
        String contextPath = httpRequest.getContextPath();

        // Kiểm tra xem người dùng hiện tại có phải là admin không
        boolean isLoggedInAsAdmin = (session != null && session.getAttribute("isAdmin") != null && (Boolean)session.getAttribute("isAdmin"));

        // Xác định URI của trang đăng nhập chung
        String loginPageURI = contextPath + "/taikhoan.jsp";

        // Kiểm tra nếu request là đến một tài nguyên trong thư mục /admin/
        // VÀ người dùng KHÔNG phải là admin
        // VÀ request KHÔNG phải là đến trang đăng nhập (để tránh vòng lặp chuyển hướng)
        // VÀ request KHÔNG phải là đến LoginServlet (để cho phép đăng nhập)
        if (requestURI.startsWith(contextPath + "/admin/") &&
            !isLoggedInAsAdmin &&
            !requestURI.equals(loginPageURI) && // Tránh chuyển hướng nếu đã ở trang đăng nhập
            !requestURI.equals(contextPath + "/LoginServlet")) { // Tránh chặn servlet đăng nhập

            // Chuyển hướng về trang đăng nhập chung với thông báo lỗi
            httpResponse.sendRedirect(loginPageURI + "?error=Bạn không có quyền truy cập trang quản trị.");
            return; // Quan trọng: dừng chuỗi filter/servlet
        }

        // Nếu là admin, hoặc không phải trang admin, hoặc đang ở trang đăng nhập/servlet đăng nhập, cho phép request tiếp tục
        chain.doFilter(request, response);
    }

    public void destroy() {
        // Hủy filter
    }
}