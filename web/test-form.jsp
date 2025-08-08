<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Test Form</title>
</head>
<body>
    <h1>Test Form</h1>
    <form action="BuyNowServlet" method="post">
        <input type="text" name="customerName" placeholder="Customer Name" required><br>
        <input type="text" name="customerPhone" placeholder="Customer Phone" required><br>
        <input type="text" name="shippingAddress" placeholder="Shipping Address" required><br>
        <textarea name="notes" placeholder="Notes"></textarea><br>
        <button type="submit">Submit</button>
    </form>
</body>
</html> 