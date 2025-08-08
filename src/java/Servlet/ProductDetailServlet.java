package Servlet; // Đảm bảo package name này khớp với vị trí file của bạn

import dal.ProductDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Product; // Import lớp Product của bạn
import java.io.IOException;

// Ánh xạ Servlet này tới một URL logic riêng biệt.
// Khi người dùng truy cập /product-detail?id=X, Servlet này sẽ xử lý.
// Đây là URL bạn sẽ sử dụng trong các liên kết từ trang danh sách sản phẩm.
@WebServlet(name = "ProductDetailServlet", urlPatterns = {"/product-detail"}) 
public class ProductDetailServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        try {
            // Lấy ID sản phẩm từ request
            String idParam = request.getParameter("id"); // Kiểm tra tên tham số, phải khớp với tên trong URL (vd: product-detail?id=...)
            int productId = -1; // Giá trị mặc định hoặc lỗi
            
            if (idParam != null && !idParam.isEmpty()) {
                try {
                    productId = Integer.parseInt(idParam);
                } catch (NumberFormatException e) {
                    // Xử lý khi ID không phải là số hợp lệ
                    request.setAttribute("errorMessage", "ID sản phẩm không hợp lệ.");
                    request.getRequestDispatcher("error.jsp").forward(request, response);
                    return; // Dừng xử lý
                }
            } else {
                // Xử lý khi không có ID sản phẩm trong request
                request.setAttribute("errorMessage", "Vui lòng cung cấp ID sản phẩm.");
                request.getRequestDispatcher("error.jsp").forward(request, response);
                return; // Dừng xử lý
            }

            // Tạo đối tượng DAO
            ProductDAO productDAO = new ProductDAO();
            
            // Lấy sản phẩm từ DAO
            Product product = productDAO.getProductById(productId); // Dòng này trả về null nếu không tìm thấy

            // KIỂM TRA ĐỐI TƯỢNG 'product' CÓ NULL HAY KHÔNG!
           if (product != null) {
    // Đặt đối tượng product vào request attribute để chuyển sang JSP
    request.setAttribute("productDetail", product); 

    // CHỈ ĐỊNH ĐÚNG TÊN FILE JSP ĐỂ HIỂN THỊ CHI TIẾT SẢN PHẨM
    // Ví dụ: file JSP của bạn tên là "product-detail.jsp" và nằm ở gốc webapp
    request.getRequestDispatcher("/sp1.jsp").forward(request, response); 
    
    // Hoặc nếu JSP nằm trong thư mục 'views':
    // request.getRequestDispatcher("/views/product-detail.jsp").forward(request, response); 

} else {
    // Trường hợp không tìm thấy sản phẩm
    request.setAttribute("errorMessage", "Sản phẩm bạn tìm không tồn tại hoặc đã bị xóa.");
    request.getRequestDispatcher("/error.jsp").forward(request, response); // Chuyển hướng đến trang lỗi
}

        } catch (ServletException | IOException e) {
            System.err.println("Error in ProductDetailServlet: " + e.getMessage());
            request.setAttribute("errorMessage", "Đã xảy ra lỗi hệ thống.");
            request.getRequestDispatcher("error.jsp").forward(request, response);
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
}