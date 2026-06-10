package entity;

public class Student {
    private String sno;
    private String sname;
    private String sgender;
    private int sage;
    private String smajor;

    public Student() {
    }

    public Student(String sno, String sname, String sgender, int sage, String smajor) {
        this.sno = sno;
        this.sname = sname;
        this.sgender = sgender;
        this.sage = sage;
        this.smajor = smajor;
    }

    public String getSno() {
        return sno;
    }

    public void setSno(String sno) {
        this.sno = sno;
    }

    public String getSname() {
        return sname;
    }

    public void setSname(String sname) {
        this.sname = sname;
    }

    public String getSgender() {
        return sgender;
    }

    public void setSgender(String sgender) {
        this.sgender = sgender;
    }

    public int getSage() {
        return sage;
    }

    public void setSage(int sage) {
        this.sage = sage;
    }

    public String getSmajor() {
        return smajor;
    }

    public void setSmajor(String smajor) {
        this.smajor = smajor;
    }
}
