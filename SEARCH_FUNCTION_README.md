# 🔍 Chức Năng Tìm Kiếm Sản Phẩm

## 📋 Tổng quan
Đã implement thành công chức năng tìm kiếm sản phẩm cho website bán quần áo. Chức năng này cho phép người dùng tìm kiếm sản phẩm theo tên, mô tả và loại sản phẩm.

## 🚀 Các tính năng đã implement

### 1. SearchServlet
- **File**: `src/java/Servlet/SearchServlet.java`
- **URL Mapping**: `/search`
- **Chức năng**:
  - Xử lý request GET/POST từ form tìm kiếm
  - Tìm kiếm trong database theo tên sản phẩm, mô tả, loại sản phẩm
  - Sử dụng LIKE query với pattern matching
  - Trả về danh sách sản phẩm phù hợp

### 2. Trang Kết Quả Tìm Kiếm
- **File**: `web/search-results.jsp`
- **Chức năng**:
  - Hiển thị kết quả tìm kiếm dạng grid
  - Hiển thị thông tin sản phẩm: tên, giá, mô tả
  - Highlight từ khóa tìm kiếm
  - Nút "Thêm vào giỏ hàng" cho mỗi sản phẩm
  - Thông báo khi không tìm thấy kết quả
  - Responsive design cho mobile/tablet

### 3. Form Tìm Kiếm
- **Đã cập nhật** trong tất cả các trang JSP:
  - `web/trangchu.jsp`
  - `web/aothun.jsp`
  - `web/aokhoac.jsp`
  - `web/quan.jsp`
  - `web/cart.jsp`
  - `web/sp1.jsp`
  - Và các trang khác...

## 🎯 Cách sử dụng

### 1. Tìm kiếm từ bất kỳ trang nào
1. Nhập từ khóa vào ô "Tìm kiếm sản phẩm..."
2. Nhấn nút tìm kiếm hoặc Enter
3. Kết quả sẽ hiển thị trên trang `search-results.jsp`

### 2. Test chức năng
- Truy cập: `http://localhost:8080/your-app/test-search.jsp`
- Sử dụng các link test có sẵn
- Hoặc nhập từ khóa tùy ý

## 🔧 Cấu trúc Database Query

```sql
SELECT id, ten_san_pham, gia, mo_ta, loai_san_pham, 
       so_luong_ton_kho, duong_dan_hinh_anh, duong_dan_chi_tiet 
FROM san_pham 
WHERE LOWER(ten_san_pham) LIKE LOWER(?) 
   OR LOWER(mo_ta) LIKE LOWER(?) 
   OR LOWER(loai_san_pham) LIKE LOWER(?) 
ORDER BY ten_san_pham ASC
```

## 📱 Responsive Design
- **Desktop**: Grid layout với 3-4 cột
- **Tablet**: Grid layout với 2-3 cột  
- **Mobile**: Grid layout với 1-2 cột
- **Search form**: Responsive với flexbox

## 🎨 UI/UX Features
- ✅ Gradient background đẹp mắt
- ✅ Card design cho sản phẩm
- ✅ Hover effects
- ✅ Loading states
- ✅ Error handling
- ✅ Highlight từ khóa tìm kiếm
- ✅ Smooth animations

## 🛠️ Technical Details

### Files đã tạo:
1. `src/java/Servlet/SearchServlet.java` - Servlet xử lý tìm kiếm
2. `web/search-results.jsp` - Trang hiển thị kết quả
3. `web/test-search.jsp` - Trang test chức năng
4. `SEARCH_FUNCTION_README.md` - File hướng dẫn này

### Files đã sửa:
- Tất cả các trang JSP có form search đã được cập nhật để hoạt động

### Dependencies:
- Jakarta Servlet API
- JSTL (JSP Standard Tag Library)
- Font Awesome (cho icons)
- CSS Grid & Flexbox

## 🧪 Testing

### Test Cases:
1. **Tìm kiếm với từ khóa có kết quả**:
   - "áo" → hiển thị tất cả sản phẩm áo
   - "thun" → hiển thị áo thun
   - "quần" → hiển thị quần

2. **Tìm kiếm với từ khóa không có kết quả**:
   - "xyz123" → hiển thị thông báo "Không tìm thấy"

3. **Tìm kiếm với từ khóa rỗng**:
   - Redirect về trang chủ

4. **Test responsive**:
   - Kiểm tra trên mobile, tablet, desktop

## 🚀 Deployment
1. Build project với Ant
2. Deploy lên server
3. Test chức năng search
4. Kiểm tra responsive trên các thiết bị

## 📞 Support
Nếu có vấn đề gì, hãy kiểm tra:
1. Database connection
2. Servlet mapping trong web.xml
3. JSTL library
4. Console logs cho errors

---
*Chức năng search đã được implement hoàn chỉnh và sẵn sàng sử dụng! 🎉* 