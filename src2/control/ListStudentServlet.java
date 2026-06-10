package control;

import model.StudentModel;
import entity.Student;
import util.PageBean;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

public class ListStudentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doPost(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String pageStr = request.getParameter("page");
        String keyword = request.getParameter("keyword");

        int currentPage = 1;
        try {
            currentPage = Integer.parseInt(pageStr);
            if (currentPage < 1) currentPage = 1;
        } catch (Exception e) {
            currentPage = 1;
        }

        StudentModel model = new StudentModel();
        PageBean<Student> pageBean = model.findByPage(currentPage, 8, keyword);
        request.setAttribute("pageBean", pageBean);
        if (keyword != null) request.setAttribute("keyword", keyword);
        request.getRequestDispatcher("/jsp/studentlist.jsp").forward(request, response);
    }
}
