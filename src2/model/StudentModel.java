package model;

import dbutil.Dbconn;
import entity.Student;
import util.PageBean;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class StudentModel {

    public List<Student> findAll() {
        List<Student> list = new ArrayList<Student>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = Dbconn.getConnection();
            String sql = "SELECT * FROM student ORDER BY sno";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Student s = new Student();
                s.setSno(rs.getString("sno"));
                s.setSname(rs.getString("sname"));
                s.setSgender(rs.getString("sgender"));
                s.setSage(rs.getInt("sage"));
                s.setSmajor(rs.getString("smajor"));
                list.add(s);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            Dbconn.closeAll(rs, pstmt, conn);
        }
        return list;
    }

    public PageBean<Student> findByPage(int currentPage, int pageSize, String keyword) {
        List<Student> list = new ArrayList<Student>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        int totalCount = 0;
        try {
            conn = Dbconn.getConnection();
            String countSql;
            String querySql;
            if (keyword != null && !keyword.trim().isEmpty()) {
                countSql = "SELECT COUNT(*) FROM student WHERE sno LIKE ? OR sname LIKE ? OR smajor LIKE ?";
                querySql = "SELECT * FROM student WHERE sno LIKE ? OR sname LIKE ? OR smajor LIKE ? ORDER BY sno LIMIT ?, ?";
            } else {
                countSql = "SELECT COUNT(*) FROM student";
                querySql = "SELECT * FROM student ORDER BY sno LIMIT ?, ?";
            }

            pstmt = conn.prepareStatement(countSql);
            if (keyword != null && !keyword.trim().isEmpty()) {
                String like = "%" + keyword.trim() + "%";
                pstmt.setString(1, like);
                pstmt.setString(2, like);
                pstmt.setString(3, like);
            }
            rs = pstmt.executeQuery();
            if (rs.next()) {
                totalCount = rs.getInt(1);
            }
            rs.close();
            pstmt.close();

            pstmt = conn.prepareStatement(querySql);
            int idx = 1;
            if (keyword != null && !keyword.trim().isEmpty()) {
                String like = "%" + keyword.trim() + "%";
                pstmt.setString(idx++, like);
                pstmt.setString(idx++, like);
                pstmt.setString(idx++, like);
            }
            pstmt.setInt(idx++, (currentPage - 1) * pageSize);
            pstmt.setInt(idx, pageSize);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Student s = new Student();
                s.setSno(rs.getString("sno"));
                s.setSname(rs.getString("sname"));
                s.setSgender(rs.getString("sgender"));
                s.setSage(rs.getInt("sage"));
                s.setSmajor(rs.getString("smajor"));
                list.add(s);
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            Dbconn.closeAll(rs, pstmt, conn);
        }
        return new PageBean<Student>(currentPage, pageSize, totalCount, list);
    }

    public Student findBySno(String sno) {
        Student student = null;
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = Dbconn.getConnection();
            String sql = "SELECT * FROM student WHERE sno=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, sno);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                student = new Student();
                student.setSno(rs.getString("sno"));
                student.setSname(rs.getString("sname"));
                student.setSgender(rs.getString("sgender"));
                student.setSage(rs.getInt("sage"));
                student.setSmajor(rs.getString("smajor"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            Dbconn.closeAll(rs, pstmt, conn);
        }
        return student;
    }

    public boolean insert(Student student) {
        boolean result = false;
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = Dbconn.getConnection();
            String sql = "INSERT INTO student (sno, sname, sgender, sage, smajor) VALUES (?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, student.getSno());
            pstmt.setString(2, student.getSname());
            pstmt.setString(3, student.getSgender());
            pstmt.setInt(4, student.getSage());
            pstmt.setString(5, student.getSmajor());
            int rows = pstmt.executeUpdate();
            if (rows > 0) result = true;
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            Dbconn.closeAll(null, pstmt, conn);
        }
        return result;
    }

    public boolean update(Student student) {
        boolean result = false;
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = Dbconn.getConnection();
            String sql = "UPDATE student SET sname=?, sgender=?, sage=?, smajor=? WHERE sno=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, student.getSname());
            pstmt.setString(2, student.getSgender());
            pstmt.setInt(3, student.getSage());
            pstmt.setString(4, student.getSmajor());
            pstmt.setString(5, student.getSno());
            int rows = pstmt.executeUpdate();
            if (rows > 0) result = true;
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            Dbconn.closeAll(null, pstmt, conn);
        }
        return result;
    }

    public boolean delete(String sno) {
        boolean result = false;
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = Dbconn.getConnection();
            String sql = "DELETE FROM student WHERE sno=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, sno);
            int rows = pstmt.executeUpdate();
            if (rows > 0) result = true;
        } catch (Exception e) {
            e.printStackTrace();
        } finally {
            Dbconn.closeAll(null, pstmt, conn);
        }
        return result;
    }

    public int batchInsert(List<Student> students) {
        int count = 0;
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = Dbconn.getConnection();
            conn.setAutoCommit(false);
            String sql = "INSERT INTO student (sno, sname, sgender, sage, smajor) VALUES (?, ?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            for (Student s : students) {
                pstmt.setString(1, s.getSno());
                pstmt.setString(2, s.getSname());
                pstmt.setString(3, s.getSgender());
                pstmt.setInt(4, s.getSage());
                pstmt.setString(5, s.getSmajor());
                pstmt.addBatch();
                count++;
            }
            pstmt.executeBatch();
            conn.commit();
        } catch (Exception e) {
            try {
                if (conn != null) conn.rollback();
            } catch (Exception ex) {
                ex.printStackTrace();
            }
            count = 0;
            e.printStackTrace();
        } finally {
            try {
                if (conn != null) conn.setAutoCommit(true);
            } catch (Exception e) {
                e.printStackTrace();
            }
            Dbconn.closeAll(null, pstmt, conn);
        }
        return count;
    }
}
