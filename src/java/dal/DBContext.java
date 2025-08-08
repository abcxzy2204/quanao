/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://netbeans/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dal;

import java.sql.Connection;
import java.sql.DriverManager;

/**
 *
 * @author MSI
 */
public class DBContext {
    public static Connection getConnection() throws Exception {
        // Cập nhật tên database thành 'ql'
String url = "jdbc:mysql://localhost:3306/ql?useSSL=false&serverTimezone=UTC";        String user = "root";
        String pass = "2204";
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(url, user, pass);
    }
}