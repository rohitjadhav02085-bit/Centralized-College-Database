-- Centralized College Database Advanced | MySQL 8+
CREATE DATABASE IF NOT EXISTS ccd CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ccd;
SET FOREIGN_KEY_CHECKS=0;
DROP TABLE IF EXISTS library_issue, fee_payment, exam_result, attendance, student, courses, instructor, department;
SET FOREIGN_KEY_CHECKS=1;

CREATE TABLE department (
 department_id INT PRIMARY KEY, department_name VARCHAR(100) NOT NULL UNIQUE,
 hod_name VARCHAR(120), created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE instructor (
 instructor_id INT PRIMARY KEY, instructor_name VARCHAR(120) NOT NULL,
 email VARCHAR(160) UNIQUE, phone VARCHAR(20), designation VARCHAR(80) DEFAULT 'Assistant Professor',
 department_id INT NOT NULL,
 CONSTRAINT fk_instructor_department FOREIGN KEY (department_id) REFERENCES department(department_id)
 ON UPDATE CASCADE ON DELETE RESTRICT
);
CREATE TABLE courses (
 course_id INT PRIMARY KEY, course_code VARCHAR(20) NOT NULL UNIQUE, course_name VARCHAR(120) NOT NULL,
 department_id INT NOT NULL, instructor_id INT NULL, course_duration VARCHAR(60) NOT NULL,
 credits TINYINT UNSIGNED DEFAULT 4,
 CONSTRAINT fk_course_department FOREIGN KEY (department_id) REFERENCES department(department_id),
 CONSTRAINT fk_course_instructor FOREIGN KEY (instructor_id) REFERENCES instructor(instructor_id) ON DELETE SET NULL
);
-- One row represents a student's enrollment in a course.
CREATE TABLE student (
 student_id INT NOT NULL, course_id INT NOT NULL, student_name VARCHAR(120) NOT NULL,
 email VARCHAR(160), gender ENUM('Male','Female','Other') DEFAULT 'Other', age TINYINT UNSIGNED NOT NULL,
 phone VARCHAR(20), address VARCHAR(255) NOT NULL, admission_year SMALLINT NOT NULL,
 semester TINYINT UNSIGNED DEFAULT 5, status ENUM('Active','Inactive','Graduated') DEFAULT 'Active',
 PRIMARY KEY(student_id,course_id),
 CONSTRAINT fk_student_course FOREIGN KEY(course_id) REFERENCES courses(course_id) ON UPDATE CASCADE ON DELETE RESTRICT,
 INDEX idx_student_name(student_name), INDEX idx_admission_year(admission_year), INDEX idx_student_email(email)
);
CREATE TABLE attendance (
 attendance_id BIGINT AUTO_INCREMENT PRIMARY KEY, student_id INT NOT NULL, course_id INT NOT NULL,
 attendance_date DATE NOT NULL, status ENUM('Present','Absent','Late') NOT NULL DEFAULT 'Present',
 marked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_attendance(student_id,course_id,attendance_date),
 CONSTRAINT fk_attendance_enrollment FOREIGN KEY(student_id,course_id) REFERENCES student(student_id,course_id) ON DELETE CASCADE
);
CREATE TABLE exam_result (
 result_id BIGINT AUTO_INCREMENT PRIMARY KEY, student_id INT NOT NULL, course_id INT NOT NULL,
 exam_type ENUM('Internal','Midterm','End Semester','Practical') NOT NULL,
 exam_date DATE NOT NULL, marks_obtained DECIMAL(5,2) NOT NULL, max_marks DECIMAL(5,2) NOT NULL DEFAULT 100,
 grade VARCHAR(3),
 CONSTRAINT fk_result_enrollment FOREIGN KEY(student_id,course_id) REFERENCES student(student_id,course_id) ON DELETE CASCADE,
 CHECK(marks_obtained >= 0 AND max_marks > 0 AND marks_obtained <= max_marks),
 INDEX idx_result_student(student_id)
);
CREATE TABLE fee_payment (
 payment_id BIGINT AUTO_INCREMENT PRIMARY KEY, student_id INT NOT NULL, course_id INT NOT NULL,
 academic_year VARCHAR(9) NOT NULL, fee_type ENUM('Tuition','Exam','Library','Other') DEFAULT 'Tuition',
 amount DECIMAL(10,2) NOT NULL, paid_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
 due_date DATE, payment_date DATE, payment_mode ENUM('Cash','UPI','Card','Bank Transfer') DEFAULT 'UPI',
 payment_status ENUM('Paid','Partial','Pending') DEFAULT 'Pending',
 CONSTRAINT fk_fee_enrollment FOREIGN KEY(student_id,course_id) REFERENCES student(student_id,course_id) ON DELETE CASCADE,
 CHECK(amount >= 0 AND paid_amount >= 0 AND paid_amount <= amount)
);
CREATE TABLE library_issue (
 issue_id BIGINT AUTO_INCREMENT PRIMARY KEY, student_id INT NOT NULL, course_id INT NOT NULL,
 book_title VARCHAR(180) NOT NULL, issue_date DATE NOT NULL, due_date DATE NOT NULL, return_date DATE,
 issue_status ENUM('Issued','Returned','Overdue') DEFAULT 'Issued',
 CONSTRAINT fk_library_enrollment FOREIGN KEY(student_id,course_id) REFERENCES student(student_id,course_id) ON DELETE CASCADE
);

INSERT INTO department(department_id,department_name,hod_name) VALUES
(1,'Information Technology','Dr. A. Kulkarni'),(2,'Computer Science','Dr. S. Joshi'),
(3,'Mechanical Engineering','Dr. P. Deshmukh'),(4,'Electronics & Telecommunication','Dr. M. Patil'),
(5,'Civil Engineering','Dr. R. Pawar'),(6,'Electrical Engineering','Dr. N. Shinde');
INSERT INTO instructor(instructor_id,instructor_name,email,phone,designation,department_id) VALUES
(101,'Anita Sharma','anita.sharma@college.edu','9876501001','Associate Professor',1),
(102,'Prakash Deshmukh','prakash.d@college.edu','9876501002','Assistant Professor',2),
(103,'Sanjay Patil','sanjay.p@college.edu','9876501003','Professor',3),
(104,'Meera Joshi','meera.j@college.edu','9876501004','Assistant Professor',4),
(105,'Rahul Pawar','rahul.p@college.edu','9876501005','Assistant Professor',5),
(106,'Neha Shinde','neha.s@college.edu','9876501006','Associate Professor',6),
(107,'Vijay More','vijay.m@college.edu','9876501007','Assistant Professor',1),
(108,'Kavita Jadhav','kavita.j@college.edu','9876501008','Assistant Professor',2);
INSERT INTO courses(course_id,course_code,course_name,department_id,instructor_id,course_duration,credits) VALUES
(201,'IT501','Database Management Systems',1,101,'1 Semester',4),(202,'CS502','Data Structures & Algorithms',2,102,'1 Semester',4),
(203,'ME503','Engineering Mechanics',3,103,'1 Semester',3),(204,'ET504','Digital Electronics',4,104,'1 Semester',4),
(205,'CE505','Surveying',5,105,'1 Semester',3),(206,'EE506','Electrical Machines',6,106,'1 Semester',4),
(207,'IT507','Web Technology',1,107,'1 Semester',3),(208,'CS508','Operating Systems',2,108,'1 Semester',4),
(209,'IT509','Python Programming',1,101,'1 Semester',3),(210,'CS510','Computer Networks',2,102,'1 Semester',4);

-- 60 realistic synthetic student-course enrollment records (IDs and contacts are fictional).
INSERT INTO student(student_id,course_id,student_name,email,gender,age,phone,address,admission_year,semester,status) VALUES
(1001,201,'Aarav Patil','aarav.patil1001@example.edu','Male',20,'9000001001','Nanded, Maharashtra',2024,5,'Active'),
(1002,201,'Ananya Joshi','ananya.joshi1002@example.edu','Female',20,'9000001002','Latur, Maharashtra',2024,5,'Active'),
(1003,202,'Vivaan Shinde','vivaan.shinde1003@example.edu','Male',21,'9000001003','Pune, Maharashtra',2023,7,'Active'),
(1004,202,'Diya Kulkarni','diya.kulkarni1004@example.edu','Female',20,'9000001004','Nanded, Maharashtra',2024,5,'Active'),
(1005,203,'Aditya Deshmukh','aditya.deshmukh1005@example.edu','Male',22,'9000001005','Aurangabad, Maharashtra',2023,7,'Active'),
(1006,204,'Isha Pawar','isha.pawar1006@example.edu','Female',19,'9000001006','Parbhani, Maharashtra',2025,3,'Active'),
(1007,205,'Arjun More','arjun.more1007@example.edu','Male',21,'9000001007','Nanded, Maharashtra',2023,7,'Active'),
(1008,206,'Saanvi Jadhav','saanvi.jadhav1008@example.edu','Female',20,'9000001008','Hingoli, Maharashtra',2024,5,'Active'),
(1009,207,'Reyansh Pawar','reyansh.pawar1009@example.edu','Male',19,'9000001009','Latur, Maharashtra',2025,3,'Active'),
(1010,208,'Aadhya Shinde','aadhya.shinde1010@example.edu','Female',21,'9000001010','Nanded, Maharashtra',2023,7,'Active'),
(1011,209,'Krishna Patil','krishna.patil1011@example.edu','Male',20,'9000001011','Parbhani, Maharashtra',2024,5,'Active'),
(1012,210,'Myra Joshi','myra.joshi1012@example.edu','Female',19,'9000001012','Pune, Maharashtra',2025,3,'Active'),
(1013,201,'Atharv Kulkarni','atharv.kulkarni1013@example.edu','Male',21,'9000001013','Nanded, Maharashtra',2023,7,'Active'),
(1014,202,'Sara Deshmukh','sara.deshmukh1014@example.edu','Female',20,'9000001014','Beed, Maharashtra',2024,5,'Active'),
(1015,203,'Ishaan More','ishaan.more1015@example.edu','Male',19,'9000001015','Latur, Maharashtra',2025,3,'Active'),
(1016,204,'Pari Patil','pari.patil1016@example.edu','Female',21,'9000001016','Nanded, Maharashtra',2023,7,'Active'),
(1017,205,'Rudra Shinde','rudra.shinde1017@example.edu','Male',20,'9000001017','Jalna, Maharashtra',2024,5,'Active'),
(1018,206,'Navya Pawar','navya.pawar1018@example.edu','Female',19,'9000001018','Hingoli, Maharashtra',2025,3,'Active'),
(1019,207,'Dhruv Jadhav','dhruv.jadhav1019@example.edu','Male',21,'9000001019','Nanded, Maharashtra',2023,7,'Active'),
(1020,208,'Aarohi More','aarohi.more1020@example.edu','Female',20,'9000001020','Parbhani, Maharashtra',2024,5,'Active'),
(1021,209,'Kabir Patil','kabir.patil1021@example.edu','Male',19,'9000001021','Pune, Maharashtra',2025,3,'Active'),
(1022,210,'Anvi Shinde','anvi.shinde1022@example.edu','Female',21,'9000001022','Nanded, Maharashtra',2023,7,'Active'),
(1023,201,'Ritvik Joshi','ritvik.joshi1023@example.edu','Male',20,'9000001023','Latur, Maharashtra',2024,5,'Active'),
(1024,202,'Kiara Pawar','kiara.pawar1024@example.edu','Female',19,'9000001024','Beed, Maharashtra',2025,3,'Active'),
(1025,203,'Om Deshmukh','om.deshmukh1025@example.edu','Male',22,'9000001025','Nanded, Maharashtra',2023,7,'Active'),
(1026,204,'Prisha Kulkarni','prisha.kulkarni1026@example.edu','Female',20,'9000001026','Aurangabad, Maharashtra',2024,5,'Active'),
(1027,205,'Yash More','yash.more1027@example.edu','Male',19,'9000001027','Hingoli, Maharashtra',2025,3,'Active'),
(1028,206,'Riya Jadhav','riya.jadhav1028@example.edu','Female',21,'9000001028','Nanded, Maharashtra',2023,7,'Active'),
(1029,207,'Atharv Pawar','atharv.pawar1029@example.edu','Male',20,'9000001029','Parbhani, Maharashtra',2024,5,'Active'),
(1030,208,'Mahi Patil','mahi.patil1030@example.edu','Female',19,'9000001030','Latur, Maharashtra',2025,3,'Active'),
(1031,209,'Dev Shinde','dev.shinde1031@example.edu','Male',21,'9000001031','Nanded, Maharashtra',2023,7,'Active'),
(1032,210,'Aanya Joshi','aanya.joshi1032@example.edu','Female',20,'9000001032','Pune, Maharashtra',2024,5,'Active'),
(1033,201,'Shaurya More','shaurya.more1033@example.edu','Male',19,'9000001033','Beed, Maharashtra',2025,3,'Active'),
(1034,202,'Tara Deshmukh','tara.deshmukh1034@example.edu','Female',21,'9000001034','Nanded, Maharashtra',2023,7,'Active'),
(1035,203,'Vihaan Patil','vihaan.patil1035@example.edu','Male',20,'9000001035','Hingoli, Maharashtra',2024,5,'Active'),
(1036,204,'Aditi Shinde','aditi.shinde1036@example.edu','Female',19,'9000001036','Parbhani, Maharashtra',2025,3,'Active'),
(1037,205,'Kiaan Pawar','kiaan.pawar1037@example.edu','Male',21,'9000001037','Nanded, Maharashtra',2023,7,'Active'),
(1038,206,'Ira Kulkarni','ira.kulkarni1038@example.edu','Female',20,'9000001038','Latur, Maharashtra',2024,5,'Active'),
(1039,207,'Ayaan Jadhav','ayaan.jadhav1039@example.edu','Male',19,'9000001039','Pune, Maharashtra',2025,3,'Active'),
(1040,208,'Zara More','zara.more1040@example.edu','Female',21,'9000001040','Nanded, Maharashtra',2023,7,'Active'),
(1041,209,'Manav Patil','manav.patil1041@example.edu','Male',20,'9000001041','Beed, Maharashtra',2024,5,'Active'),
(1042,210,'Ishita Joshi','ishita.joshi1042@example.edu','Female',19,'9000001042','Hingoli, Maharashtra',2025,3,'Active'),
(1043,201,'Parth Shinde','parth.shinde1043@example.edu','Male',21,'9000001043','Nanded, Maharashtra',2023,7,'Active'),
(1044,202,'Meera Pawar','meera.pawar1044@example.edu','Female',20,'9000001044','Aurangabad, Maharashtra',2024,5,'Active'),
(1045,203,'Rohan Deshmukh','rohan.deshmukh1045@example.edu','Male',19,'9000001045','Parbhani, Maharashtra',2025,3,'Active'),
(1046,204,'Sia Kulkarni','sia.kulkarni1046@example.edu','Female',21,'9000001046','Nanded, Maharashtra',2023,7,'Active'),
(1047,205,'Neil More','neil.more1047@example.edu','Male',20,'9000001047','Latur, Maharashtra',2024,5,'Active'),
(1048,206,'Vanya Jadhav','vanya.jadhav1048@example.edu','Female',19,'9000001048','Pune, Maharashtra',2025,3,'Active'),
(1049,207,'Samar Pawar','samar.pawar1049@example.edu','Male',21,'9000001049','Nanded, Maharashtra',2023,7,'Active'),
(1050,208,'Aisha Patil','aisha.patil1050@example.edu','Female',20,'9000001050','Beed, Maharashtra',2024,5,'Active'),
(1051,209,'Rudra Joshi','rudra.joshi1051@example.edu','Male',19,'9000001051','Hingoli, Maharashtra',2025,3,'Active'),
(1052,210,'Nisha Shinde','nisha.shinde1052@example.edu','Female',21,'9000001052','Nanded, Maharashtra',2023,7,'Active'),
(1053,201,'Aarav Pawar','aarav.pawar1053@example.edu','Male',20,'9000001053','Parbhani, Maharashtra',2024,5,'Active'),
(1054,202,'Rhea More','rhea.more1054@example.edu','Female',19,'9000001054','Latur, Maharashtra',2025,3,'Active'),
(1055,203,'Kunal Patil','kunal.patil1055@example.edu','Male',21,'9000001055','Nanded, Maharashtra',2023,7,'Active'),
(1056,204,'Pihu Deshmukh','pihu.deshmukh1056@example.edu','Female',20,'9000001056','Pune, Maharashtra',2024,5,'Active'),
(1057,205,'Advait Shinde','advait.shinde1057@example.edu','Male',19,'9000001057','Beed, Maharashtra',2025,3,'Active'),
(1058,206,'Mira Jadhav','mira.jadhav1058@example.edu','Female',21,'9000001058','Nanded, Maharashtra',2023,7,'Active'),
(1059,207,'Rishabh Kulkarni','rishabh.kulkarni1059@example.edu','Male',20,'9000001059','Hingoli, Maharashtra',2024,5,'Active'),
(1060,208,'Tanvi Pawar','tanvi.pawar1060@example.edu','Female',19,'9000001060','Parbhani, Maharashtra',2025,3,'Active');

-- Sample attendance, exam, fee and library records for project demonstration.
INSERT INTO attendance(student_id,course_id,attendance_date,status)
SELECT student_id,course_id,CURRENT_DATE,IF(MOD(student_id,5)=0,'Absent',IF(MOD(student_id,7)=0,'Late','Present')) FROM student;
INSERT INTO attendance(student_id,course_id,attendance_date,status)
SELECT student_id,course_id,DATE_SUB(CURRENT_DATE, INTERVAL 1 DAY),IF(MOD(student_id,6)=0,'Absent','Present') FROM student;
INSERT INTO exam_result(student_id,course_id,exam_type,exam_date,marks_obtained,max_marks,grade)
SELECT student_id,course_id,'Internal','2026-10-15',65+MOD(student_id,31),100,
CASE WHEN 65+MOD(student_id,31)>=90 THEN 'A+' WHEN 65+MOD(student_id,31)>=80 THEN 'A' WHEN 65+MOD(student_id,31)>=70 THEN 'B' ELSE 'C' END FROM student;
INSERT INTO fee_payment(student_id,course_id,academic_year,fee_type,amount,paid_amount,due_date,payment_date,payment_mode,payment_status)
SELECT student_id,course_id,'2026-2027','Tuition',45000,IF(MOD(student_id,4)=0,20000,IF(MOD(student_id,5)=0,0,45000)), '2026-12-31',
IF(MOD(student_id,4)=0,'2026-10-20',IF(MOD(student_id,5)=0,NULL,'2026-09-15')),'UPI',
IF(MOD(student_id,4)=0,'Partial',IF(MOD(student_id,5)=0,'Pending','Paid')) FROM student;
INSERT INTO library_issue(student_id,course_id,book_title,issue_date,due_date,return_date,issue_status)
SELECT student_id,course_id,IF(MOD(student_id,2)=0,'Database System Concepts','Fundamentals of Computer Science'),
'2026-10-01','2026-11-15',NULL,'Issued' FROM student WHERE MOD(student_id,3)=0;

-- Useful DBMS views for viva/demo
CREATE OR REPLACE VIEW v_student_directory AS
SELECT s.student_id,s.student_name,s.email,s.phone,s.admission_year,s.semester,s.status,
 c.course_code,c.course_name,d.department_name,i.instructor_name
FROM student s JOIN courses c ON c.course_id=s.course_id
JOIN department d ON d.department_id=c.department_id LEFT JOIN instructor i ON i.instructor_id=c.instructor_id;
CREATE OR REPLACE VIEW v_fee_balance AS
SELECT student_id,course_id,academic_year,amount,paid_amount,(amount-paid_amount) AS balance,payment_status FROM fee_payment;
