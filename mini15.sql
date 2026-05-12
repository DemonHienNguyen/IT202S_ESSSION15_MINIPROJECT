DROP DATABASE IF EXISTS `ArmyManagement`;

CREATE DATABASE `ArmyManagement`;
USE `ArmyManagement`;

CREATE TABLE `UNITS`(
	`unit_id`		INT				PRIMARY KEY			AUTO_INCREMENT,
    `unit_name`		VARCHAR(255)	NOT NULL,
    `location`		VARCHAR(100)	NOT NULL,
    `commander_name`VARCHAR(100)	NOT NULL
);

CREATE TABLE `SOLDIERS`(
	`soldier_id`	INT				PRIMARY KEY			AUTO_INCREMENT,
    `full_name`		VARCHAR(255)	NOT NULL,
    `rank_level`	VARCHAR(100)	NOT NULL,
    `phone_number`	VARCHAR(15)		UNIQUE,
    `unit_id`		INT 			NOT NULL,
    `birth_date`	DATETIME		CHECK (`birth_date` < '2026-05-12'),
    CONSTRAINT `Fk_Unit_Soldier`
    FOREIGN KEY (`unit_id`) REFERENCES `UNITS` (`unit_id`)
    ON DELETE CASCADE
);

CREATE TABLE `MISSIONS`(
	`mission_id`	INT 			PRIMARY KEY			AUTO_INCREMENT,
    `mission_name`	VARCHAR(100)	NOT NULL,
    `start_date`	DATETIME		DEFAULT(CURRENT_DATE()),
    `budget`		BIGINT			CHECK(`budget` > 0),
    `status`		VARCHAR(100)	CHECK(`status` IN ('Planned', 'Ongoing', 'Completed'))
);

CREATE TABLE `ASSIGNMENTS`(
	`assignment_id`	INT 			PRIMARY KEY 		AUTO_INCREMENT,
    `soldier_id`	INT 			NOT NULL,
    `mission_id`	INT 			NOT NULL,
    `role`			VARCHAR(100)	NOT NULL,
    `assigned_date`	DATETIME 		DEFAULT (CURRENT_DATE()),
    
    CONSTRAINT `Fk_Soldier_Assignment`
    FOREIGN KEY (`soldier_id`) REFERENCES `SOLDIERS`(`soldier_id`)
    ON DELETE CASCADE,
    
    CONSTRAINT `Fk_Mission_Assignment`
    FOREIGN KEY (`mission_id`) REFERENCES `MISSIONS`(`mission_id`)
    ON DELETE CASCADE
);

CREATE TABLE `TRAINING_LOG`(
	`log_id`		INT 			PRIMARY KEY 		AUTO_INCREMENT,
    `soldier_id`	INT 			NOT NULL,
    `activity_name`	VARCHAR(100)	NOT NULL,
    `result_score`	DECIMAL(4,2) 	CHECK(`result_score` BETWEEN 0.00 AND 10.00)	DEFAULT 5.0,
    `log_date`		DATETIME		NOT NULL,
    CONSTRAINT `Fk_Soldier_Log`
    FOREIGN KEY (`soldier_id`) REFERENCES `SOLDIERS` (`soldier_id`)
);

INSERT INTO `UNITS`
VALUES
	(1, 'Sư đoàn Bộ binh 1', 'Hà Nội', 'Nguyễn Chí Thanh'),
	(2, 'Lữ đoàn Đặc công 2', 'Nha Trang', 'Phạm Văn Trà'),
	(3, 'Trung đoàn Pháo binh 3', 'Đà Nẵng', 'Trần Can'),
	(4, 'Sư đoàn Không quân 4', 'Biên Hòa', 'Lê Trọng Tấn'),
	(5, 'Bộ tư lệnh Vùng 5 Hải quân', 'Phú Quốc', 'Nguyễn Văn Hiến');

INSERT INTO `SOLDIERS`
VALUES 
	(101, 'Nguyễn Văn Quyết', 'Thượng úy', '090111222', 1, '1995-05-15'),
	(102, 'Trần Minh Chiến', 'Trung úy', '090333444', 1, '1998-11-20'),
	(103, 'Lê Hồng Anh', 'Thiếu tá', '091555666', 2, '1985-02-10'),
	(104, 'Phạm Đức Thắng', 'Thượng úy', '098777888', 3, '2001-07-25'),
	(105, 'Hoàng Phi Hổ', 'Binh nhất', '097999000', 5, '2003-12-30');
INSERT INTO `MISSIONS`
VALUES
	(501, 'Chiến dịch Xanh', '2024-01-01', 600000000, 'Ongoing'),
	(502, 'Cứu hộ bão lũ', '2024-05-10', 200000000, 'Completed'),
	(503, 'Chiến dịch Biên giới', '2024-06-15', 1500000000, 'Planned'),
	(504, 'Diễn tập thực địa', '2024-03-20', 450000000, 'Completed'),
	(505, 'Tuần tra biển đảo', '2024-02-15', 800000000, 'Ongoing');
INSERT INTO `ASSIGNMENTS`
VALUES
	(1, 101, 501, 'Chỉ huy mũi nhọn', '2024-01-01'),
	(2, 102, 501, 'Trinh sát', '2024-01-01'),
	(3, 103, 502, 'Đội trưởng cứu hộ', '2024-05-10'),
	(4, 104, 504, 'Pháo thủ', '2024-03-20'),
	(5, 105, 505, 'Tuần tra viên', '2024-02-15');
INSERT INTO `TRAINING_LOG`
VALUES 
	(1, 101, 'Bắn súng AK47', 9.5, '2024-01-10'),
	(2, 102, 'Chạy vũ trang 10km', 4.5, '2023-12-15'),
	(3, 103, 'Chiến thuật đặc công', 8.0, '2024-02-20'),
	(4, 104, 'Kỹ thuật pháo binh', 2.5, '2023-11-05'),
	(5, 105, 'Bơi sinh tồn', 7.0, '2024-03-01');
    

-- 1. Tăng budget (ngân sách) thêm 15% cho các nhiệm vụ có trạng thái Ongoing và có ngân sách dưới 500,000,000.
UPDATE `missions`
SET `budget` = `budget` * 1.15
WHERE `status` = 'Ongoing';

-- 2. Xóa các nhật ký huấn luyện (training_log) có điểm result_score dưới 3.0 và ghi nhận trước năm 2024.
DELETE FROM `training_log`
WHERE `result_score` < 3.0 AND `log_date` < '2024-01-01';

-- 3. Liệt kê full_name, rank_level và unit_id của các quân nhân có cấp bậc là "Thượng úy" hoặc thuộc đơn vị có ID là 1.
SELECT S.`full_name`, S. `rank_level`, U.`unit_id`
FROM `soldiers` S 
INNER JOIN `units` U  ON U.`unit_id` = S. `unit_id`
WHERE S. `rank_level` = 'Thượng úy' OR U.`unit_id` = 1;
-- 4. Liệt kê các nhiệm vụ có ngân sách từ 100tr đến 500tr và tên nhiệm vụ bắt đầu bằng chữ "Chiến dịch".
SELECT `mission_id`, `mission_name`, `start_date`, `budget`
FROM `missions`
WHERE (`budget` BETWEEN 100000000 AND 500000000) AND (`mission_name` LIKE 'Chiến%');

-- 5. Hiển thị danh sách quân nhân sắp xếp theo ngày sinh tăng dần, chỉ lấy 3 người ở trang thứ 2 (sử dụng LIMIT, OFFSET).
SELECT `soldier_id`, `full_name`, `rank_level`
FROM `soldiers`
ORDER BY `birth_date` ASC
LIMIT 3
OFFSET 3;

-- 6. Hiển thị danh sách gồm: Họ tên quân nhân, Tên đơn vị, Tên nhiệm vụ và Vai trò của quân nhân đó trong nhiệm vụ.
SELECT S. `full_name`, U.`unit_name`, M.`mission_name`, A.`role`
FROM `soldiers` S
INNER JOIN `units` U ON U .`unit_id` = S.`unit_id`
INNER JOIN `assignments` A ON A. `soldier_id` = S.`soldier_id`
INNER JOIN `missions` M ON M.`mission_id` = A.`mission_id`;

-- 7. Thống kê tổng ngân sách các nhiệm vụ Completed theo từng đơn vị (hiển thị Tên đơn vị và Tổng ngân sách), chỉ lấy đơn vị có tổng trên 1 tỷ.
SELECT  U. `unit_name`, SUM(M.`budget`) AS `Tổng Ngân sách`
FROM `units` U
LEFT JOIN `soldiers` S ON S.`unit_id` = U.`unit_id`
LEFT JOIN `assignments` A ON A. `soldier_id` = S. `soldier_id`
LEFT JOIN `missions` M ON M .`mission_id` = A .`mission_id`
GROUP BY U. `unit_name`
HAVING SUM(M.`budget`) > 1000000000;
-- 8. Tìm quân nhân có điểm trung bình huấn luyện (result_score) cao nhất trong toàn quân.
SELECT S. `soldier_id`, S.`full_name`, TL. `result_score`
FROM `training_log` TL
INNER JOIN `soldiers` S ON S.`soldier_id` = TL.`soldier_id`
WHERE TL. `result_score` =  (SELECT MAX(`result_score`) FROM `training_log`);

-- 9. Tạo Index trên bảng SOLDIERS cho cột full_name và rank_level để tối ưu tìm kiếm.
CREATE INDEX idc_FullName_RankLevel ON `soldiers` (`full_name`, `rank_level`);
-- 10. Tạo một View tên vw_UnitSummary hiển thị: Tên đơn vị, Số lượng quân nhân thuộc đơn vị đó, và Số nhiệm vụ đơn vị đó đang tham gia.
CREATE OR REPLACE VIEW `vw_UnitSummary` AS
SELECT
	U. `unit_name`, 
    COUNT(S.`soldier_id`) 	AS `Tổng số lượng quân nhân`,
    COUNT(A.`soldier_id`) 	AS `Sô lượng nhiệm vụ đó tham gia`
FROM `soldiers` S
LEFT JOIN `units` U ON U. `unit_id` = S. `unit_id`
LEFT JOIN `assignments` A ON A. `soldier_id` = S. `soldier_id`
GROUP BY U. `unit_name`;

SELECT * FROM `vw_UnitSummary`;

-- 11. Viết Trigger: Khi một nhiệm vụ được cập nhật sang trạng thái Completed, tự động ghi vào training_log một bản ghi cho tất cả quân nhân tham gia nhiệm vụ đó với nội dung "Mission Accomplished".
DELIMITER //
CREATE TRIGGER Update_And_Insert_Tranning_Logs
	AFTER UPDATE
	ON missions
	FOR EACH ROW
BEGIN 
	DECLARE `p_Mission_id` INT;
    DECLARE `p_Soldier_id` INT;
    
	IF NEW.`status` = 'Completed' AND OLD .`status` <> 'Completed' THEN
    SET `p_Mission_id` = NEW.`mission_id`;
    
--     SELECT `soldier_id` INTO `p_Soldier_id`
--     FROM `assignments`
--     WHERE `mission_id` = `p_Mission_id`;
    
    INSERT INTO `training_log` (`soldier_id`, `activity_name`, `log_date`)
    SELECT 
		`soldier_id`, 
        'Mission Accomplished',
        NOW()
	FROM `assignments`
    WHERE `mission_id` = `p_Mission_id`;
	END IF;
    
END //
DELIMITER ;

DROP TRIGGER IF EXISTS Update_And_Insert_Tranning_Logs;

UPDATE `missions`
SET `status` = 'Completed'
WHERE `mission_id` = 501;

-- 12. Viết Trigger: Khi thêm mới một quân nhân, nếu rank_level để trống, hãy mặc định gán là "Binh nhì".
DELIMITER //
CREATE TRIGGER Check_RankSoldier
BEFORE INSERT
ON soldiers
FOR EACH ROW
BEGIN 
	IF TRIM(NEW.rank_level) = '' OR NEW.rank_level IS NULL THEN 
		SET NEW.rank_level = 'Binh nhì';
	END IF;
END //
DELIMITER ;

INSERT INTO `soldiers` (`full_name`, `rank_level`, `phone_number`, `unit_id`, `birth_date`)
VALUES
	("Sikibidi", " ", "0967777777", 1, "2007-07-04");
    
-- 13. Viết SP nhận vào soldier_id. Nếu quân nhân đó có điểm huấn luyện trung bình > 8.0 thì trả về "Excellent", từ 5.0 - 8.0 trả về "Good", dưới 5.0 trả về "Need Training".
DELIMITER //
CREATE PROCEDURE ac_Soldier_Score (
	IN `p_Soldier_id` 	INT,
    OUT `p_message`		VARCHAR(255)
)

BEGIN
	DECLARE `v_score_Soldier` DECIMAL(4, 2);
    
    SELECT `result_score` INTO `v_score_Soldier`
    FROM `training_log`
    WHERE `soldier_id` = `p_Soldier_id`;
    
		IF `v_score_Soldier` < 8 THEN 
			SET `p_message` = 'Excellent';
		ELSEIF `v_score_Soldier` >= 5 THEN
			SET `p_message` = 'Good';
		ELSE 
			SET `p_message` = 'Need Training';
		END IF;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS ac_Soldier_Score ;
CALL ac_Soldier_Score(101, @Msg);
SELECT @Msg;

-- 14. Viết SP thực hiện việc điều chuyển quân nhân sang đơn vị mới:
--   1. Bước 1: Cập nhật unit_id mới cho quân nhân.
--   2. Bước 2: Ghi log vào bảng training_log về việc điều chuyển đơn vị.
--   3. Sử dụng Transaction để đảm bảo nếu một bước lỗi, toàn bộ quá trình sẽ Rollback

DELIMITER //
CREATE PROCEDURE Update_Log_And_Transaction(
	IN `p_unit_id` 		INT,
    IN `p_Soldier_id` 	INT
)
BEGIN 
	DECLARE `p_Name_Soldier` VARCHAR(255);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
		ROLLBACK;
        RESIGNAL;
	END;
    
        SELECT `full_name` INTO `p_Name_Soldier`
        FROM `soldiers` 
        WHERE `soldier_id` = `p_Soldier_id`;
        
        IF `p_Name_Soldier` IS NULL THEN 
			SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lỗi: Không tìm thấy Người lính cần chuyển';
        END IF;
        
        START TRANSACTION;
		UPDATE `soldiers`
        SET `unit_id` = `p_unit_id`
        WHERE `soldier_id` = `p_Soldier_id`;
        
		INSERT INTO `training_log` (`soldier_id`, `activity_name`, `log_date`)
        VALUES
			(`p_Soldier_id`, CONCAT(`p_Name_Soldier`, " Mã Số: ( ", `p_Soldier_id`, " )",  " Đã chuyển vào đội ", `p_unit_id`), NOW());
		COMMIT;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS Update_Log_And_Transaction;

CALL Update_Log_And_Transaction(3, 101);
