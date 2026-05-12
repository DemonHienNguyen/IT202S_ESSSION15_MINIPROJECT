DROP DATABASE IF EXISTS MiniSocialNetwork;
CREATE DATABASE MiniSocialNetwork;
USE MiniSocialNetwork;

-- 1. USERS
CREATE TABLE users (
    user_id 		INT 			PRIMARY KEY 		AUTO_INCREMENT,
    username 		VARCHAR(50) 	NOT NULL 			UNIQUE,
    `password` 		VARCHAR(255) 	NOT NULL,
    email 			VARCHAR(100) 	NOT NULL 			UNIQUE,
    created_at 		DATETIME 		DEFAULT CURRENT_TIMESTAMP
);

-- 2. POSTS
CREATE TABLE posts (
    post_id 		INT 		PRIMARY KEY 		AUTO_INCREMENT,
    user_id 		INT 		NOT NULL,
    content 		TEXT 		NOT NULL,
    like_count 		INT 		DEFAULT 0,
    comment_count 	INT 		DEFAULT 0,
    created_at 		DATETIME 	DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_posts_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE
);

CREATE TABLE comments (
    comment_id 	INT 		PRIMARY KEY 		AUTO_INCREMENT,
    post_id 	INT 		NOT NULL,
    user_id 	INT 		NOT NULL,
    content 	TEXT 		NOT NULL,
    created_at 	DATETIME 	DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_comments_post
        FOREIGN KEY (post_id)
        REFERENCES posts(post_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_comments_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE
);


CREATE TABLE friends (
    friendship_id 	INT 			PRIMARY KEY 	AUTO_INCREMENT,
    user_id 		INT 			NOT NULL,
    friend_id 		INT 			NOT NULL,
    `status` 		VARCHAR(20)		NOT NULL 		CHECK (status IN ('pending', 'accepted')),
    created_at 		DATETIME 		DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_friends_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_friends_friend
        FOREIGN KEY (friend_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    CONSTRAINT chk_no_self_friend
        CHECK (user_id <> friend_id)
);

CREATE UNIQUE INDEX uq_friend_pair ON friends ( (LEAST(user_id, friend_id)), (GREATEST(user_id, friend_id)) );



CREATE TABLE likes (
    like_id 	INT			PRIMARY KEY 		AUTO_INCREMENT,
    user_id 	INT 		NOT NULL,
    post_id 	INT 		NOT NULL,

    created_at 	DATETIME	 DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_likes_user
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_likes_post
        FOREIGN KEY (post_id)
        REFERENCES posts(post_id)
        ON DELETE CASCADE,
    CONSTRAINT uq_user_post_like
        UNIQUE (user_id, post_id)
);

-- THÊM DỮ LIỆU VÀO BẢNG 

INSERT INTO users(username, `password`, email)
VALUES
('alice', 'hashed_pw_1', 'alice@gmail.com'),
('bob', 'hashed_pw_2', 'bob@gmail.com'),
('charlie', 'hashed_pw_3', 'charlie@gmail.com'),
('david', 'hashed_pw_4', 'david@gmail.com'),
('emma', 'hashed_pw_5', 'emma@gmail.com');


-- INSERT POSTS
INSERT INTO posts(user_id, content)
VALUES
(1, 'Hôm nay học MySQL khá vui'),
(2, 'Trigger trong SQL đúng là ác mộng'),
(3, 'Đi uống trà sữa sau giờ học'),
(4, 'Fix bug từ sáng tới tối vẫn chưa xong'),
(5, 'Cuối tuần ngủ một mạch 12 tiếng');



-- INSERT COMMENTS
INSERT INTO comments(post_id, user_id, content)
VALUES
(1, 2, 'Chuẩn luôn đó'),
(1, 3, 'MySQL học cuốn thật'),
(2, 4, 'Trigger làm tôi đau đầu'),
(3, 5, 'Cho xin địa chỉ quán đi'),
(5, 1, 'Ngủ vậy mới khỏe chứ');


-- INSERT FRIENDS
INSERT INTO friends(user_id, friend_id, `status`)
VALUES
(1, 2, 'accepted'),
(1, 3, 'pending'),
(2, 4, 'accepted'),
(3, 5, 'pending'),
(4, 5, 'accepted');

INSERT INTO likes(user_id, post_id)
VALUES
(1, 2),
(2, 1),
(3, 1),
(4, 3),
(5, 4);

--  F01: Đăng ký thành viên
DELIMITER //
CREATE PROCEDURE Create_New_Account(
	IN p_new_name VARCHAR(100),
    IN p_new_Email VARCHAR(100),
    IN p_password	 VARCHAR(255)
)
BEGIN
	-- CHECK CÓ EMAIL TỒN TẠI 
    IF EXISTS (SELECT 1 FROM users WHERE email = p_new_Email) THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Có người sử dụng Email này !';
	ELSE
		INSERT INTO users(username, `password`, email)
        VALUES
			(p_new_name, SHA2(p_password, 256), p_new_Email);
	END IF;
END //
DELIMITER ;

CALL Create_New_Account('gAY', 'sIKIBIDI@GMAIL.COM', 'HienBiBuonNgu');
CALL Create_New_Account('gAY', 'alice@gmail.com', 'HienBiBuonNgu');

SELECT LENGTH(`password`) 
FROM `users`
WHERE `user_id` = LAST_INSERT_ID();

--  F02: Đăng bài viết lên
DELIMITER //
CREATE PROCEDURE Insert_New_Post(
	IN p_User_id 	INT,
    IN p_Content	TEXT
)
BEGIN
	-- KIỂM TRA CÓ NGƯỜI DÙNG THẬT HAY KHÔNG
    IF NOT EXISTS (SELECT 1 FROM users WHERE user_id = p_User_id) THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Người dùng không tồn tại !';
	-- KIỂM TRA NỘI DUNG TRỐNG
    ELSEIF TRIM(p_Content) = '' THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi:Nội dung bài viết không được để trống!';
	ELSE
		INSERT INTO posts (user_id, content)
        VALUES
			(p_User_id, p_Content);
	END IF;
END //
DELIMITER ;
-- TRƯỜNG HỢP THÊM ĐƯỢC
CALL Insert_New_Post(1, "Hôm nay nghỉ học ;;-; ");

-- TRƯỜNG HỢP LỖI USERS
CALL Insert_New_Post(10, "Hôm nay nghỉ học ;;-; ");
-- TRƯỜNG HỢP LỖI CONTENT
CALL Insert_New_Post(1, "      ");


-- F03: Thích/Hủy thích bài viết
-- SAU KHI THÊM
DELIMITER //
CREATE TRIGGER Auto_Up_Like
AFTER INSERT 
ON likes
FOR EACH ROW
BEGIN 
	UPDATE posts
    SET like_count = like_count + 1
    WHERE post_id = NEW.post_id;
END //
DELIMITER ;

-- SAU KHI XÓA
DELIMITER //
CREATE TRIGGER Auto_Down_Like
AFTER DELETE
ON likes
FOR EACH ROW
BEGIN
	UPDATE posts
    SET like_count = like_count - 1
    WHERE post_id = OLD.post_id;
END //
DELIMITER ;

INSERT INTO likes (user_id, post_id)
VALUES
	(3, 2);
    
DELETE FROM likes
WHERE user_id = 3 AND post_id = 2;

-- F04: Gửi lời mời kết bạn
DELIMITER //
CREATE TRIGGER trg_Before_Insert_Friend
BEFORE INSERT 
ON friends
FOR EACH ROW
BEGIN
	-- KHÔNG CHO TỰ KẾT BẠN
    IF NEW.user_id = NEW.friend_id THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Không thể kết bạn với chính mình';
	END IF;
    
    -- KIỂM TRA USER TỒN TẠI
    IF NOT EXISTS (
		SELECT 1
        FROM users
        WHERE user_id = NEW.user_id
    ) THEN 
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: User gửi không tồn tại';
	END IF;
    
    -- KIỂM TRA USER NHẬN TỒN TẠI
    IF NOT EXISTS (
		SELECT 1
        FROM users
        WHERE user_id = NEW.friend_id
    ) THEN 
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: User nhận không tồn tại';
	END IF;

END //
DELIMITER ;

-- CÓ KẾT BẠN NHƯ NHAU
INSERT INTO friends(user_id, friend_id,`status`)
VALUES
	(2, 1, 'pending');
-- CÓ KẾT BẠN MỚI
INSERT INTO friends(user_id, friend_id,`status`)
VALUES
	(1, 1, 'pending');
    
-- F05: Chấp nhận hoặc Hủy kết bạn

DELIMITER //
CREATE PROCEDURE sp_RespondFriendRequest(
	IN p_friendship_id		INT,
	IN p_action				VARCHAR(20),
    OUT p_message			VARCHAR(100)
)
BEGIN 
	-- NẾU KHÔNG CÓ NGƯỜI KẾT BẠN
    DECLARE p_status VARCHAR(100);
    
		SELECT `status` INTO p_status
        FROM friends
        WHERE friendship_id = p_friendship_id;
        
        IF p_status = 'accepted' THEN
			SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Lỗi: bạn đã kết bạn với người này';
        END IF;
        
		IF p_action = 'accepted' THEN
			UPDATE friends SET `status` = 'accepted' 
            WHERE friendship_id = p_friendship_id;
            SET p_message = 'Kết bạn thành công !';
		ELSEIF p_action = 'reject' THEN
			DELETE FROM friends
            WHERE friendship_id = p_friendship_id;
            SET p_message = 'Đã từ chối và Xóa lời mời kết bạn';
		ELSE
			SET p_message = 'Lỗi: Hành động không hợp lệ';
	END IF;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_RespondFriendRequest;

CALL sp_RespondFriendRequest(1, 'accepted', @msg);
SELECT @msg;

CALL sp_RespondFriendRequest(2, 'accepted', @msg);
SELECT @msg;


-- F06: Xem thông tin người dùng
CREATE OR REPLACE VIEW view_User_Profile AS
SELECT
	U.user_id,
    U.username,
    U.email,
    U.created_at AS Member_since,
    (SELECT COUNT(*) FROM posts P WHERE P.user_id = U.user_id) AS Total_Posts,
    (SELECT COUNT(*) FROM friends F 
    WHERE (F.user_id = U.user_id OR F.friend_id = U.user_id) AND (F.`status` = 'accepted')) AS total_Friends

FROM users U;

SELECT * FROM view_User_Profile;

-- F07: Xem bài viết theo từ khóa

ALTER TABLE posts 
ADD FULLTEXT (content);

DELIMITER //
CREATE PROCEDURE sp_Search_Post_By_Keyword(
	IN keyword VARCHAR(255)
)
BEGIN
	SELECT
		P.post_id,
        U.username AS Author,
        P.content,
        P.like_count,
        P.comment_count,
        P.created_at
	FROM posts P
    JOIN users U ON U.user_id = P.user_id
    WHERE MATCH(P.content) AGAINST(keyword IN NATURAL LANGUAGE MODE)
    ORDER BY P.created_at DESC;
END //
DELIMITER ;

-- F08: Thống kê số lượng bài viết, tổng lượt thích, tổng bình luận của một user
CREATE OR REPLACE VIEW view_user_activity AS
SELECT
	U.user_id,
    U.username,
    COUNT(DISTINCT P.post_id)   AS Total_Post,
    SUM(P.like_count)		    AS total_like,
    SUM(P.comment_count)		AS Total_Comment
FROM users U
LEFT JOIN posts P ON P .user_id = U.user_id
GROUP BY U.user_id, U.username;

-- XEM BÁO CÁO
DELIMITER //
CREATE PROCEDURE sp_user_activity (
	IN p_user_id	INT
)
BEGIN 
	SELECT * 
    FROM view_user_activity
    WHERE user_id = p_user_id;
END //
DELIMITER ;

CALL sp_user_activity(1);

-- F09: Gợi ý kết bạn
DELIMITER //
CREATE PROCEDURE sp_Suggest_Friends(
	IN p_user_id	INT
)
BEGIN
	WITH accepted_friend AS(
	-- LẤY DANH SÁNH BẠN HIỆN TẠI CỦA USER ĐÓ
    SELECT
		CASE
			WHEN user_id = p_user_id THEN friend_id
            ELSE user_id
		END  AS friend_user_id
	FROM friends
    WHERE (user_id = p_user_id OR friend_id = p_user_id) AND (`status` = 'accepted')
    ),
mutual_friends AS (
	-- LẤY BẠN CỦA BẠN BÈ
    SELECT
		CASE
			WHEN F.user_id = AF.friend_user_id
				THEN F.friend_id
			ELSE F.user_id
		END AS suggested_user
	FROM friends F
    JOIN accepted_friend AF
    ON (F. user_id = AF.friend_user_id OR F.friend_id = AF.friend_user_id)
    WHERE F.`status` = 'accepted'
)
	-- HIỂN THỊ GỢI Ý
    SELECT DISTINCT
		U.user_id,
		U.username,
        U.email
	FROM mutual_friends MF
    JOIN users U ON U. user_id = MF.suggested_user
    WHERE 
		U.user_id <> p_user_id
    -- KHÔNG GỢI TS NGƯỜI ĐÃ LÀ BẠN
    AND U.user_id NOT IN (
		SELECT friend_user_id
        FROM accepted_friend);
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_Suggest_Friends;

CALL sp_Suggest_Friends(3);


-- cách 2:
DELIMITER //

CREATE PROCEDURE suggest_friend(
    IN p_user_id INT
)
BEGIN

WITH my_friends AS (
    -- Danh sách bạn hiện tại
    SELECT friend_id AS fid
    FROM friends
    WHERE user_id = p_user_id
      AND status = 'accepted'

    UNION

    SELECT user_id AS fid
    FROM friends
    WHERE friend_id = p_user_id
      AND status = 'accepted'
),

suggested AS (

    -- Bạn của bạn
    SELECT f2.friend_id AS suggested_id
    FROM my_friends mf
    JOIN friends f2
        ON f2.user_id = mf.fid
       AND f2.status = 'accepted'
    WHERE f2.friend_id <> p_user_id

    UNION ALL

    SELECT f2.user_id AS suggested_id
    FROM my_friends mf
    JOIN friends f2
        ON f2.friend_id = mf.fid
       AND f2.status = 'accepted'
    WHERE f2.user_id <> p_user_id
)
SELECT
    u.user_id,
    u.username,
    COUNT(*) AS mutual_friends

FROM suggested s
JOIN users u
    ON u.user_id = s.suggested_id

-- Loại người đã là bạn
WHERE s.suggested_id NOT IN (
    SELECT fid
    FROM my_friends
)
GROUP BY u.user_id, u.username
ORDER BY mutual_friends DESC;
END //
DELIMITER ;

CALL suggest_friend(2);

-- F10:
DELETE FROM posts
WHERE post_id = 1;

-- F11: Quản lý xóa tài khoản

SET SQL_SAFE_UPDATES = 0;

DELIMITER //
CREATE PROCEDURE Admin_Delete_User(
    IN p_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;
    START TRANSACTION;
    -- kiểm tra user tồn tại
    IF NOT EXISTS (
        SELECT 1
        FROM users
        WHERE user_id = p_user_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Người dùng không tồn tại';
    ELSE
        -- Xóa likes do user tạo
        DELETE FROM likes
        WHERE user_id = p_user_id;
        -- Xóa comments do user tạo
        DELETE FROM comments
        WHERE user_id = p_user_id;
        -- Xóa quan hệ bạn bè
        DELETE FROM friends
        WHERE user_id = p_user_id
           OR friend_id = p_user_id;
        -- Xóa bài viết
        -- comments + likes của post sẽ tự cascade
        DELETE FROM posts
        WHERE user_id = p_user_id;
        -- xóa user
        DELETE FROM users
        WHERE user_id = p_user_id;
        COMMIT;
    END IF;
END //
DELIMITER ; 


DROP PROCEDURE IF EXISTS Admin_Delete_User;
CALL Admin_Delete_User(1);