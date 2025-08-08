package Servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet(name = "CartServlet", urlPatterns = {"/cart"})
public class CartServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Chuyển hướng đến trang giỏ hàng
        request.getRequestDispatcher("cart.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession();

        // Lấy thông tin sản phẩm và số lượng từ form
        String productIdStr = request.getParameter("productId");
        String quantityStr = request.getParameter("quantity");
        int productId = -1;
        int quantity = 1;
        String removeStr = request.getParameter("remove");
        boolean isRemove = (removeStr != null && removeStr.equals("1"));
        try {
            productId = Integer.parseInt(productIdStr);
            quantity = Integer.parseInt(quantityStr);
            if (quantity <= 0) quantity = 1;
        } catch (Exception e) {
            // Nếu lỗi, bỏ qua
        }

        // Lấy giỏ hàng từ session (Map<Integer, Integer>: productId -> quantity)
        Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
        if (cart == null) {
            cart = new HashMap<>();
        }
        if (isRemove) {
            cart.remove(productId);
        } else {
            if (quantity > 0) {
                cart.put(productId, quantity);
            }
        }
        session.setAttribute("cart", cart);

        // Quay lại trang trước (nếu có), hoặc về trang chủ
        String referer = request.getHeader("referer");
        if (referer != null && !referer.isEmpty()) {
            response.sendRedirect(referer);
        } else {
            response.sendRedirect(request.getContextPath() + "/home");
        }
    }
}
