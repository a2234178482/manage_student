package model;

import dbutil.Dbconn;
import entity.Admin;
import util.PasswordUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class AdminModel {

    public Admin login(String username, String password) {
        Admin admin = null;
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = Dbconn.getConnection();
            String sql = "SELECT * FROM admin WHERE username=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                String salt = rs.getString("salt");
                String storedPwd = rs.getString("password");
                if (PasswordUtil.verify(password, salt, storedPwd)) {
                    admin = new Admin();
                    admin.setId(rs.getInt("id"));
                    admin.setUsername(rs.getString("username"));
                    admin.setRealname(rs.getString("realname"));
                    admin.setRole(rs.getString("role"));
                    admin.setLastLogin(rs.getString("last_login"));
                    admin.setCreateTime(rs.getString("create_time"));
                    updateLastLogin(admin.getId());
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            Dbconn.closeAll(rs, pstmt, conn);
        }
        return admin;
    }

    private void updateLastLogin(int adminId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = Dbconn.getConnection();
            String sql = "UPDATE admin SET last_login=NOW() WHERE id=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, adminId);
            pstmt.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            Dbconn.closeAll(null, pstmt, conn);
        }
    }

    public boolean changePassword(int adminId, String oldPassword, String newPassword) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = Dbconn.getConnection();
            String sql = "SELECT salt, password FROM admin WHERE id=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, adminId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                String salt = rs.getString("salt");
                String storedPwd = rs.getString("password");
                if (PasswordUtil.verify(oldPassword, salt, storedPwd)) {
                    pstmt.close();
                    String newSalt = PasswordUtil.generateSalt();
                    String newEncrypted = PasswordUtil.encrypt(newPassword, newSalt);
                    sql = "UPDATE admin SET password=?, salt=? WHERE id=?";
                    pstmt = conn.prepareStatement(sql);
                    pstmt.setString(1, newEncrypted);
                    pstmt.setString(2, newSalt);
                    pstmt.setInt(3, adminId);
                    int rows = pstmt.executeUpdate();
                    return rows > 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            Dbconn.closeAll(rs, pstmt, conn);
        }
        return false;
    }
}
