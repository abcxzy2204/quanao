package Servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import model.Product;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import dal.ProductDAO;
import java.util.ArrayList;

@WebServlet(name = "ProductListServlet", urlPatterns = {"/home", "/aothun", "/aokhoac", "/quan"})
public class ProductListServlet extends HttpServlet {

    private ProductDAO productDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        productDAO = new ProductDAO();
    }

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        String servletPath = request.getServletPath();
        if ("/aothun".equals(servletPath)) {
            // Lấy tất cả sản phẩm, sau đó lọc id từ 13 đến 18
            List<Product> allProducts = productDAO.getAllProducts();
            List<Product> aothunProducts = new ArrayList<>();
            for (Product p : allProducts) {
                if (p.getId() >= 13 && p.getId() <= 18) {
                    aothunProducts.add(p);
                }
            }
            request.setAttribute("productList", aothunProducts);
            request.getRequestDispatcher("/aothun.jsp").forward(request, response);
        } else if ("/aokhoac".equals(servletPath)) {
            // Lấy tất cả sản phẩm, sau đó lọc id từ 7 đến 12
            List<Product> allProducts = productDAO.getAllProducts();
            List<Product> aokhoacProducts = new ArrayList<>();
            for (Product p : allProducts) {
                if (p.getId() >= 7 && p.getId() <= 12) {
                    aokhoacProducts.add(p);
                }
            }
            request.setAttribute("productList", aokhoacProducts);
            request.getRequestDispatcher("/aokhoac.jsp").forward(request, response);
        } else if ("/quan".equals(servletPath)) {
            // Lấy tất cả sản phẩm, sau đó lọc id từ 19 đến 24
            List<Product> allProducts = productDAO.getAllProducts();
            List<Product> quanProducts = new ArrayList<>();
            for (Product p : allProducts) {
                if (p.getId() >= 19 && p.getId() <= 24) {
                    quanProducts.add(p);
                }
            }
            request.setAttribute("productList", quanProducts);
            request.getRequestDispatcher("/quan.jsp").forward(request, response);
        } else {
            // Mặc định: lấy 6 sản phẩm đầu tiên cho trang chủ
            List<Product> productList = productDAO.getProductsLimited(6);
            request.setAttribute("productList", productList);
            request.getRequestDispatcher("/trangchu.jsp").forward(request, response);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    public String getServletInfo() {
        return "Servlet hiển thị danh sách sản phẩm";
    }
}