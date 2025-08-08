// Ví dụ
package model;

import java.util.Date;
import java.util.List; // Để lưu danh sách các sản phẩm trong đơn hàng

public class Order {
    private int id;
    private int userId;
    private Date orderDate;
    private double totalAmount;
    private String status; // "Pending", "Processing", "Shipped", "Delivered", "Cancelled"
    private String shippingAddress;
    private String customerName;
    private String customerPhone;
    private String customerUsername; // Thêm để hiển thị tên user
    private String customerEmail;    // Thêm để hiển thị email user
    private String notes;            // Ghi chú đơn hàng
    private Date shippedDate;        // Ngày giao hàng
    private String trackingNumber;   // Mã theo dõi đơn hàng

    private List<OrderItem> items; // Danh sách các mặt hàng trong đơn hàng

    // Constructor
    public Order() {}

    public Order(int id, int userId, Date orderDate, double totalAmount, String status) {
        this.id = id;
        this.userId = userId;
        this.orderDate = orderDate;
        this.totalAmount = totalAmount;
        this.status = status;
    }

    public Order(int id, int userId, Date orderDate, double totalAmount, String status, 
                String shippingAddress, String customerName, String customerPhone) {
        this.id = id;
        this.userId = userId;
        this.orderDate = orderDate;
        this.totalAmount = totalAmount;
        this.status = status;
        this.shippingAddress = shippingAddress;
        this.customerName = customerName;
        this.customerPhone = customerPhone;
    }

    // Getters
    public int getId() { return id; }
    public int getUserId() { return userId; }
    public Date getOrderDate() { return orderDate; }
    public double getTotalAmount() { return totalAmount; }
    public String getStatus() { return status; }
    public String getShippingAddress() { return shippingAddress; }
    public String getCustomerName() { return customerName; }
    public String getCustomerPhone() { return customerPhone; }
    public String getCustomerUsername() { return customerUsername; }
    public String getCustomerEmail() { return customerEmail; }
    public String getNotes() { return notes; }
    public Date getShippedDate() { return shippedDate; }
    public String getTrackingNumber() { return trackingNumber; }
    public List<OrderItem> getItems() { return items; }

    // Setters
    public void setId(int id) { this.id = id; }
    public void setUserId(int userId) { this.userId = userId; }
    public void setOrderDate(Date orderDate) { this.orderDate = orderDate; }
    public void setTotalAmount(double totalAmount) { this.totalAmount = totalAmount; }
    public void setStatus(String status) { this.status = status; }
    public void setShippingAddress(String shippingAddress) { this.shippingAddress = shippingAddress; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }
    public void setCustomerPhone(String customerPhone) { this.customerPhone = customerPhone; }
    public void setCustomerUsername(String customerUsername) { this.customerUsername = customerUsername; }
    public void setCustomerEmail(String customerEmail) { this.customerEmail = customerEmail; }
    public void setNotes(String notes) { this.notes = notes; }
    public void setShippedDate(Date shippedDate) { this.shippedDate = shippedDate; }
    public void setTrackingNumber(String trackingNumber) { this.trackingNumber = trackingNumber; }
    public void setItems(List<OrderItem> items) { this.items = items; }

    // Helper methods
    public String getStatusDisplayName() {
        switch (status) {
            case "Pending": return "Chờ xử lý";
            case "Processing": return "Đang xử lý";
            case "Shipped": return "Đang Giao";
            case "Delivered": return "Đã nhận hàng";
            case "Cancelled": return "Đã hủy";
            default: return status;
        }
    }

    public String getStatusColor() {
        if (status == null) {
            return "#6c757d"; // Màu xám mặc định nếu status null
        }
        switch (status) {
            case "Pending": return "#ffa500"; // Orange
            case "Processing": return "#007bff"; // Blue
            case "Shipped": return "#17a2b8"; // Cyan cho Đang Giao
            case "Delivered": return "#6f42c1"; // Purple
            case "Cancelled": return "#dc3545"; // Red
            default: return "#6c757d";
        }
    }

    public int getTotalItems() {
        if (items == null) return 0;
        return items.stream().mapToInt(OrderItem::getQuantity).sum();
    }
}