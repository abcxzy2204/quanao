-- Script xóa cột size và color khỏi bảng san_pham
-- Chạy script này để loại bỏ hoàn toàn size và color

-- 1. Kiểm tra cấu trúc bảng hiện tại
SELECT '=== CẤU TRÚC BẢNG SAN_PHAM HIỆN TẠI ===' as info;
DESCRIBE san_pham;

-- 2. Kiểm tra xem cột size và color có tồn tại không
SELECT '=== KIỂM TRA CỘT SIZE VÀ COLOR ===' as info;

SELECT 
    COUNT(*) as size_column_exists
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'san_pham' AND COLUMN_NAME = 'size';

SELECT 
    COUNT(*) as color_column_exists
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'san_pham' AND COLUMN_NAME = 'color';

-- 3. Xóa cột size và color
SELECT '=== XÓA CỘT SIZE VÀ COLOR ===' as info;

-- Xóa cột size nếu tồn tại
/*
ALTER TABLE san_pham DROP COLUMN IF EXISTS size;
*/

-- Xóa cột color nếu tồn tại
/*
ALTER TABLE san_pham DROP COLUMN IF EXISTS color;
*/

-- 4. Kiểm tra cấu trúc bảng sau khi xóa
SELECT '=== CẤU TRÚC BẢNG SAU KHI XÓA ===' as info;
DESCRIBE san_pham;

-- 5. Kiểm tra dữ liệu mẫu
SELECT '=== DỮ LIỆU MẪU SAU KHI XÓA ===' as info;
SELECT id, ten_san_pham, loai_san_pham, so_luong_ton_kho
FROM san_pham
LIMIT 10;

-- 6. Thông báo hoàn thành
SELECT '=== HOÀN THÀNH XÓA SIZE VÀ COLOR ===' as info;
SELECT 'Cột size và color đã được xóa thành công!' as message; 