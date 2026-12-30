package com.example.score.web;

import com.example.score.model.Course;
import com.example.score.service.ScoreService;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.List;

@WebServlet("/teacher/courses")
public class CourseListServlet extends HttpServlet {
    private final ScoreService gradeService = new ScoreService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Course> courses = gradeService.listCourses();
        request.setAttribute("courses", courses);
        request.getRequestDispatcher("/WEB-INF/views/teacher/courses.jsp").forward(request, response);
    }
}
