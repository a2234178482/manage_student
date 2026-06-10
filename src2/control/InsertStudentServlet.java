package control;

import model.StudentModel;
import entity.Student;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

public class InsertStudentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.getRequestDispatcher("/jsp/studentinsert.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String sno = request.getParameter("sno");
        String sname = request.getParameter("sname");
        String sgender = request.getParameter("sgender");
        int sage = Integer.parseInt(request.getParameter("sage"));
        String smajor = request.getParameter("smajor");

        Student student = new Student(sno, sname, sgender, sage, smajor);
        StudentModel model = new StudentModel();
        boolean result = model.insert(student);

        if (result) {
            request.setAttribute("msg", "添加成功！");
        } else {
            request.setAttribute("msg", "添加失败！学号可能已存在");
        }
        request.getRequestDispatcher("/jsp/studentinsert.jsp").forward(request, response);
    }
}
