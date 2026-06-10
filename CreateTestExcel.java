import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.apache.poi.ss.usermodel.*;
import java.io.FileOutputStream;

public class CreateTestExcel {
    public static void main(String[] args) throws Exception {
        XSSFWorkbook wb = new XSSFWorkbook();
        Sheet sheet = wb.createSheet("students");
        String[] headers = {"sno", "sname", "sgender", "sage", "smajor"};
        Row headerRow = sheet.createRow(0);
        for (int i = 0; i < headers.length; i++) {
            headerRow.createCell(i).setCellValue(headers[i]);
        }
        String[][] data = {
            {"2021010", "test1", "male", "20", "CS"},
            {"2021011", "test2", "female", "21", "SE"}
        };
        for (int i = 0; i < data.length; i++) {
            Row row = sheet.createRow(i + 1);
            for (int j = 0; j < data[i].length; j++) {
                if (j == 3) row.createCell(j).setCellValue(Integer.parseInt(data[i][j]));
                else row.createCell(j).setCellValue(data[i][j]);
            }
        }
        FileOutputStream fos = new FileOutputStream("d:/java——code/java web/test_students.xlsx");
        wb.write(fos);
        fos.close();
        wb.close();
        System.out.println("Test Excel created successfully");
    }
}
