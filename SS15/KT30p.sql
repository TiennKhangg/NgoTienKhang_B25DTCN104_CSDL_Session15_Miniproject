CREATE DATABASE Miniprojet_Kt30p;
USE Miniprojet_Kt30p;

-- Tạo bảng
CREATE TABLE students(
	student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) 

);
CREATE TABLE subjects (
	subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK (credits > 0)
);
CREATE TABLE grades(
	student_id VARCHAR(5),
    subject_id VARCHAR(5),
    score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
	FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (subject_id) REFERENCES subjects(subject_id)

);
CREATE TABLE grade_log(
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES students(student_id)
    
);
INSERT INTO students (student_id, full_name, total_debt) VALUES
('SV01', 'Nguyen Van An', 6000000),
('SV03', 'Tran Minh Duc', 3000000),
('SV04', 'Le Thu Ha', 0);


INSERT INTO subjects (subject_id, subject_name, credits) VALUES
('MH01', 'Co so du lieu', 3),
('MH02', 'Lap trinh Java', 4),
('MH03', 'Thiet ke Web', 3);


INSERT INTO grades (student_id, subject_id, score) VALUES
('SV01', 'MH01', 8.5),
('SV01', 'MH02', 3.5),
('SV03', 'MH01', 7.0),
('SV04', 'MH03', 2.5);

-- A 
-- Caau 1
DELIMITER //

CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN
    IF (NEW.score < 0) THEN
        SET NEW.score = 0;
        
    ELSEIF (NEW.score > 10) THEN
        SET NEW.score = 10;
    END IF;
END //
DELIMITER ;
INSERT INTO grades (student_id, subject_id, score) VALUES
('SV05', 'MH03', -1);

-- B
-- Cau 3
DELIMITER //
CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades
FOR EACH ROW
BEGIN
    INSERT INTO grade_log(student_id, old_score, new_score)
    VALUES (
        OLD.student_id,
        OLD.score,
        NEW.score
    );
END //
DELIMITER ;

-- Cau 5

DELIMITER //
CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE ON grades
for each row
BEGIN

    IF OLD.score >= 4.0 then
        signal sqlstate '45000'
        set message_text = 'Qua môn rồi khong được sửa';
    END IF;
END //
DELIMITER ;