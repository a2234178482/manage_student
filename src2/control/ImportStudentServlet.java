package control;

import model.StudentModel;
import entity.Student;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;

import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;

@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 10 * 1024 * 1024, maxRequestSize = 20 * 1024 * 1024)
public class ImportStudentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.getRequestDispatcher("/jsp/studentimport.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        Part filePart = request.getPart("excelFile");
        String fileName = filePart.getSubmittedFileName();

        if (fileName == null || fileName.isEmpty()) {
            request.setAttribute("msg", "请选择要上传的文件！");
            request.getRequestDispatcher("/jsp/studentimport.jsp").forward(request, response);
            return;
        }

        String ext = fileName.substring(fileName.lastIndexOf(".")).toLowerCase();
        if (!ext.equals(".xls") && !ext.equals(".xlsx")) {
            request.setAttribute("msg", "文件格式错误！仅支持 .xls 和 .xlsx 文件");
            request.getRequestDispatcher("/jsp/studentimport.jsp").forward(request, response);
            return;
        }

        List<Student> students = new ArrayList<Student>();
        int errorRows = 0;

        try (InputStream is = filePart.getInputStream()) {
            Workbook workbook;
            if (ext.equals(".xlsx")) {
                workbook = new XSSFWorkbook(is);
            } else {
                workbook = new HSSFWorkbook(is);
            }

            Sheet sheet = workbook.getSheetAt(0);
            int rowCount = sheet.getLastRowNum();

            for (int i = 1; i <= rowCount; i++) {
                Row row = sheet.getRow(i);
                if (row == null) continue;

                try {
                    String sno = getCellValue(row.getCell(0));
                    String sname = getCellValue(row.getCell(1));
                    String sgender = getCellValue(row.getCell(2));
                    String sageStr = getCellValue(row.getCell(3));
                    String smajor = getCellValue(row.getCell(4));

                    if (sno.isEmpty() || sname.isEmpty()) {
                        errorRows++;
                        continue;
                    }

                    int sage = 0;
                    try {
                        sage = Integer.parseInt(sageStr);
                    } catch (NumberFormatException e) {
                        errorRows++;
                        continue;
                    }

                    Student s = new Student(sno, sname, sgender, sage, smajor);
                    students.add(s);
                } catch (Exception e) {
                    errorRows++;
                }
            }

            workbook.close();
        } catch (Exception e) {
            request.setAttribute("msg", "文件读取失败：" + e.getMessage());
            request.getRequestDispatcher("/jsp/studentimport.jsp").forward(request, response);
            return;
        }

        if (students.isEmpty()) {
            request.setAttribute("msg", "文件中没有有效数据！");
            request.getRequestDispatcher("/jsp/studentimport.jsp").forward(request, response);
            return;
        }

        StudentModel model = new StudentModel();
        int count = model.batchInsert(students);

        request.setAttribute("msg", "导入完成！成功 " + count + " 条，跳过 " + errorRows + " 条");
        request.getRequestDispatcher("/jsp/studentimport.jsp").forward(request, response);
    }

    private String getCellValue(Cell cell) {
        if (cell == null) return "";
        switch (cell.getCellType()) {
            case STRING:
                return cell.getStringCellValue().trim();
            case NUMERIC:
                if (DateUtil.isCellDateFormatted(cell)) {
                    return cell.getDateCellValue().toString();
                }
                double d = cell.getNumericCellValue();
                if (d == (long) d) {
                    return String.valueOf((long) d);
                }
                return String.valueOf(d);
            case BOOLEAN:
                return String.valueOf(cell.getBooleanCellValue());
            case FORMULA:
                return cell.getCellFormula();
            default:
                return "";
        }
    }
}
