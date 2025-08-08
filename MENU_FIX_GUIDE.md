# 🔧 Hướng Dẫn Sửa Lỗi Menu Layout

## 🎯 Vấn Đề
"Tài Khoản" và "Đăng Ký" trong menu trang search không hiển thị cùng một hàng.

## 🔍 Nguyên Nhân
CSS cho `.navbar-right .menu-list` chưa được cấu hình đúng để đảm bảo các items hiển thị cùng một hàng.

## ✅ Giải Pháp

### 1. CSS Cần Thêm/Sửa

Thêm các CSS rules sau vào file `web/search-results.jsp`:

```css
.navbar-right .menu-list {
    display: flex;
    align-items: center;
    gap: 15px;
    flex-wrap: nowrap;
    list-style: none;
    margin: 0;
    padding: 0;
    flex-direction: row;
}

.navbar-right .menu-list li {
    display: flex;
    align-items: center;
    white-space: nowrap;
}

.user-info-desktop {
    display: inline-flex;
    align-items: center;
    white-space: nowrap;
}
```

### 2. Kiểm Tra HTML Structure

Đảm bảo HTML có cấu trúc như sau:

```html
<div class="navbar-right">
    <ul class="menu-list auth-menu">
        <c:choose>
            <c:when test="${not empty sessionScope.loggedInUser}">
                <li class="user-info user-info-desktop">
                    <!-- User info content -->
                </li>
            </c:when>
            <c:otherwise>
                <li class="user-info-desktop"><a href="#">Tài Khoản</a></li>
                <li class="user-info-desktop"><a href="#">Đăng Ký</a></li>
            </c:otherwise>
        </c:choose>
    </ul>
</div>
```

### 3. Test File

Sử dụng file `web/test-menu.html` để kiểm tra layout menu.

## 🚀 Cách Test

1. **Mở file test**: `http://localhost:8080/your-app/test-menu.html`
2. **Kiểm tra menu**: Xem "Tài Khoản" và "Đăng Ký" có nằm cùng một hàng không
3. **Test responsive**: Thay đổi kích thước browser để kiểm tra mobile menu

## 📱 Responsive Design

### Desktop (> 768px)
- Menu hiển thị ngang
- "Tài Khoản" và "Đăng Ký" nằm cùng một hàng

### Mobile (≤ 768px)
- Hamburger menu
- Menu items hiển thị dọc trong slide-out panel

## 🔧 Debug Steps

### Nếu vẫn không hoạt động:

1. **Clear browser cache**
2. **Check CSS specificity**: Đảm bảo CSS rules có độ ưu tiên cao
3. **Inspect element**: Sử dụng Developer Tools để kiểm tra CSS
4. **Check for conflicts**: Tìm CSS rules khác có thể override

### CSS Specificity Fix

Nếu cần, thêm `!important`:

```css
.navbar-right .menu-list {
    display: flex !important;
    flex-direction: row !important;
    flex-wrap: nowrap !important;
}
```

## 📋 Checklist

- [ ] CSS rules đã được thêm vào file
- [ ] HTML structure đúng
- [ ] Test trên desktop browser
- [ ] Test trên mobile browser
- [ ] Clear cache và reload
- [ ] Kiểm tra Developer Tools console

## 🎯 Expected Result

Sau khi áp dụng fix:
- "Tài Khoản" và "Đăng Ký" hiển thị cùng một hàng
- Menu responsive hoạt động tốt
- Không có lỗi CSS trong console

---

**Lưu ý**: Nếu vẫn có vấn đề, hãy kiểm tra:
1. CSS conflicts với rules khác
2. Browser compatibility
3. CSS loading order 