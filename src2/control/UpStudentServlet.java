package control;

import model.StudentModel;
import entity.Student;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

public class UpStudentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String sno = request.getParameter("sno");
        StudentModel model = new StudentModel();
        Student student = model.findBySno(sno);
        request.setAttribute("student", student);
        request.getRequestDispatcher("/jsp/studentupdate.jsp").forward(request, response);
    }
}
