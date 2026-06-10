package control;

import model.StudentModel;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

public class DeleteStudentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String sno = request.getParameter("sno");
        StudentModel model = new StudentModel();
        model.delete(sno);
        response.sendRedirect(request.getContextPath() + "/ListStudentServlet.do");
    }
}
