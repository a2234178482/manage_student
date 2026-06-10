package control;

import model.StudentModel;
import entity.Student;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

public class DoStudentServlet extends HttpServlet {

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
        boolean result = model.update(student);

        if (result) {
            request.setAttribute("msg", "修改成功！");
        } else {
            request.setAttribute("msg", "修改失败！");
        }
        request.setAttribute("student", student);
        request.getRequestDispatcher("/jsp/studentupdate.jsp").forward(request, response);
    }
}
