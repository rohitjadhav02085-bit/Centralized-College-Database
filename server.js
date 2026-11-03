require('dotenv').config({
    path: require('path').join(__dirname, '.env')
});
console.log("ENV FILE:", require('fs').existsSync(
    require('path').join(__dirname, '.env')
));

console.log("DB USER:", process.env.DB_USER);
console.log("DB NAME:", process.env.DB_NAME);
console.log("PASSWORD LOADED:", Boolean(process.env.DB_PASSWORD));
const express = require('express');
const mysql = require('mysql2/promise');
const path = require('path');
const app = express();
app.use(express.json({limit:'1mb'}));
app.use(express.urlencoded({extended:true}));
app.use(express.static(path.join(__dirname,'public')));
let pool;
function db() {
    if (!pool) {
        pool = mysql.createPool({
            host: process.env.DB_HOST,
            port: Number(process.env.DB_PORT || 3306),
            user: process.env.DB_USER,
            password: process.env.DB_PASSWORD,
            database: process.env.DB_NAME,
            waitForConnections: true,
            connectionLimit: 10,
            decimalNumbers: true
        });
    }

    return pool;
}
const asyncRoute = fn => (req, res) =>
    Promise.resolve(fn(req, res)).catch(err => {
        console.error('DATABASE/API ERROR:', err);

        res.status(500).json({
            error: err.message,
            code: err.code || 'UNKNOWN_ERROR'
        });
    });
app.get('/api/health',asyncRoute(async(req,res)=>{await db().query('SELECT 1');res.json({ok:true,database:'connected'});}));
app.get('/api/meta',asyncRoute(async(req,res)=>{const [[d]]=await db().query('SELECT COUNT(*) total FROM department');const [[c]]=await db().query('SELECT COUNT(*) total FROM courses');const [[i]]=await db().query('SELECT COUNT(*) total FROM instructor');res.json({departments:d.total,courses:c.total,faculty:i.total});}));
app.get('/api/stats',asyncRoute(async(req,res)=>{const [rows]=await db().query(`SELECT (SELECT COUNT(DISTINCT student_id) FROM student) students,(SELECT COUNT(*) FROM instructor) faculty,(SELECT COUNT(*) FROM courses) courses,(SELECT COUNT(*) FROM department) departments,(SELECT COUNT(*) FROM attendance WHERE attendance_date=CURRENT_DATE AND status='Present') present_today,(SELECT COUNT(*) FROM fee_payment WHERE payment_status<>'Paid') pending_fees,(SELECT COALESCE(SUM(amount-paid_amount),0) FROM fee_payment) fee_balance`);res.json(rows[0]);}));
app.get('/api/departments',asyncRoute(async(req,res)=>{const [rows]=await db().query('SELECT department_id,department_name,hod_name FROM department ORDER BY department_name');res.json(rows);}));
app.get('/api/courses',asyncRoute(async(req,res)=>{const [rows]=await db().query('SELECT c.course_id,c.course_code,c.course_name,c.course_duration,c.credits,d.department_name,i.instructor_name FROM courses c JOIN department d ON d.department_id=c.department_id LEFT JOIN instructor i ON i.instructor_id=c.instructor_id ORDER BY c.course_name');res.json(rows);}));
app.get('/api/students',asyncRoute(async(req,res)=>{const {q='',year='',department_id=''}=req.query;const where=[],vals=[];if(q){where.push('(s.student_name LIKE ? OR CAST(s.student_id AS CHAR) LIKE ? OR s.address LIKE ? OR s.email LIKE ?)');vals.push(...Array(4).fill(`%${q}%`));}if(year){where.push('s.admission_year=?');vals.push(Number(year));}if(department_id){where.push('d.department_id=?');vals.push(Number(department_id));}const [rows]=await db().query(`SELECT s.student_id,s.student_name,s.age,s.address,s.admission_year,s.email,s.phone,s.semester,s.status,c.course_id,c.course_code,c.course_name,d.department_name FROM student s JOIN courses c ON c.course_id=s.course_id JOIN department d ON d.department_id=c.department_id ${where.length?'WHERE '+where.join(' AND '):''} ORDER BY s.student_id DESC LIMIT 1000`,vals);res.json(rows);}));
app.post('/api/students',asyncRoute(async(req,res)=>{const x=req.body;const sid=Number(x.student_id),cid=Number(x.course_id),age=Number(x.age),year=Number(x.admission_year),sem=Number(x.semester||1);if(!Number.isInteger(sid)||sid<1||!Number.isInteger(cid)||!String(x.student_name||'').trim()||!Number.isInteger(age)||age<15||age>100||!Number.isInteger(year)||year<2000||year>2100||!String(x.address||'').trim())return res.status(400).json({error:'Please enter valid student details.'});await db().execute('INSERT INTO student(student_id,course_id,student_name,email,gender,age,phone,address,admission_year,semester) VALUES(?,?,?,?,?,?,?,?,?,?)',[sid,cid,String(x.student_name).trim(),x.email||null,x.gender||'Other',age,x.phone||null,String(x.address).trim(),year,sem]);res.status(201).json({message:'Student enrollment added successfully.'});}));
app.delete('/api/students/:studentId/:courseId',asyncRoute(async(req,res)=>{const [r]=await db().execute('DELETE FROM student WHERE student_id=? AND course_id=?',[Number(req.params.studentId),Number(req.params.courseId)]);if(!r.affectedRows)return res.status(404).json({error:'Student enrollment not found.'});res.json({message:'Enrollment deleted.'});}));
app.get('/api/attendance',asyncRoute(async(req,res)=>{const date=req.query.date||new Date().toISOString().slice(0,10);const [rows]=await db().query(`SELECT s.student_id,s.student_name,s.course_id,c.course_name,COALESCE(a.status,'Not Marked') status FROM student s JOIN courses c ON c.course_id=s.course_id LEFT JOIN attendance a ON a.student_id=s.student_id AND a.course_id=s.course_id AND a.attendance_date=? ORDER BY s.student_id`,[date]);res.json(rows);}));
app.post('/api/attendance',asyncRoute(async(req,res)=>{const {student_id,course_id,date,status}=req.body;if(!['Present','Absent','Late'].includes(status)||!date)return res.status(400).json({error:'Select a valid date and attendance status.'});await db().execute(`INSERT INTO attendance(student_id,course_id,attendance_date,status) VALUES(?,?,?,?) ON DUPLICATE KEY UPDATE status=VALUES(status),marked_at=CURRENT_TIMESTAMP`,[Number(student_id),Number(course_id),date,status]);res.json({message:'Attendance saved.'});}));
app.get('/api/results',asyncRoute(async(req,res)=>{const [rows]=await db().query(`SELECT r.result_id,r.student_id,s.student_name,c.course_name,r.exam_type,r.exam_date,r.marks_obtained,r.max_marks,r.grade FROM exam_result r JOIN student s ON s.student_id=r.student_id AND s.course_id=r.course_id JOIN courses c ON c.course_id=r.course_id ORDER BY r.exam_date DESC,r.student_id LIMIT 500`);res.json(rows);}));
app.get('/api/fees',asyncRoute(async(req,res)=>{const [rows]=await db().query(`SELECT f.payment_id,f.student_id,s.student_name,c.course_name,f.academic_year,f.amount,f.paid_amount,(f.amount-f.paid_amount) balance,f.payment_status,f.due_date FROM fee_payment f JOIN student s ON s.student_id=f.student_id AND s.course_id=f.course_id JOIN courses c ON c.course_id=f.course_id ORDER BY f.payment_status DESC,f.student_id LIMIT 500`);res.json(rows);}));
app.get('/api/faculty',asyncRoute(async(req,res)=>{const [rows]=await db().query(`SELECT i.instructor_id,i.instructor_name,i.email,i.phone,i.designation,d.department_name,COUNT(c.course_id) course_count FROM instructor i JOIN department d ON d.department_id=i.department_id LEFT JOIN courses c ON c.instructor_id=i.instructor_id GROUP BY i.instructor_id ORDER BY i.instructor_name`);res.json(rows);}));
app.get('/api/export/students.csv', asyncRoute(async (req, res) => {
    const [rows] = await db().query(`
        SELECT
            s.student_id,
            s.student_name,
            s.email,
            s.phone,
            s.age,
            s.gender,
            s.admission_year,
            s.semester,
            s.address,
            c.course_name,
            d.department_name
        FROM student s
        JOIN courses c
            ON c.course_id = s.course_id
        JOIN department d
            ON d.department_id = c.department_id
        ORDER BY s.student_id
    `);

    const cols = [
        'student_id',
        'student_name',
        'email',
        'phone',
        'age',
        'gender',
        'admission_year',
        'semester',
        'address',
        'course_name',
        'department_name'
    ];

    const csv = [
        cols.join(','),
        ...rows.map(row =>
            cols.map(key =>
                '"' + String(row[key] ?? '').replace(/"/g, '""') + '"'
            ).join(',')
        )
    ].join('\r\n');

    res.setHeader('Content-Type', 'text/csv; charset=utf-8');
    res.setHeader(
        'Content-Disposition',
        'attachment; filename="college-students.csv"'
    );

    res.send('\ufeff' + csv);
}));

app.get('*',(req,res)=>res.sendFile(path.join(__dirname,'public','index.html')));
const port=Number(process.env.PORT||3000);app.listen(port,()=>console.log(`Centralized College Database running at http://localhost:${port}`));
