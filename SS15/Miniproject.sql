CREATE DATABASE Miniprojet_ss15;
USE Miniprojet_ss15;

-- Tạo bảng
CREATE TABLE USER(
	user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE posts(
	post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    content TEXT NOT NULL,
    like_count INT,
    comment_count INT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES USER(user_id)
);

CREATE TABLE comments(
	comment_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
	FOREIGN KEY (user_id) REFERENCES USER(user_id),
    FOREIGN KEY (post_id) REFERENCES posts(post_id)
);

CREATE TABLE friends(
	friendship_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    friend_id INT,
    status VARCHAR(20) CHECK (status IN ('pending', 'accepted')),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES USER(user_id),
    FOREIGN KEY (friend_id) REFERENCES USER(user_id)
);

CREATE TABLE likes(
	like_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    post_id INT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES USER(user_id),
    FOREIGN KEY (post_id) REFERENCES posts(post_id)
);

-- INsert
INSERT INTO USER(username, password, email) VALUES
('lan456', 'pass456', 'lan@gmail.com'),
('tuan789', 'pass789', 'tuan@gmail.com'),
('hoa999', 'pass999', 'hoa@gmail.com'),
('admin01', 'admin123', 'admin@gmail.com');

INSERT INTO posts(user_id, content, like_count, comment_count) VALUES
(1, 'Hôm nay trời đẹp quá!', 5, 2),
(2, 'Đang học MySQL trigger.', 3, 1),
(3, 'Chơi game vui thật.', 7, 4),
(1, 'Đi ăn với bạn bè.', 2, 0),
(4, 'Cuối tuần đi du lịch.', 10, 5);

INSERT INTO comments(post_id, user_id, content) VALUES
(1, 2, 'Đúng rồi đó!'),
(1, 1, 'Thời tiết tuyệt vời.'),
(2, 2, 'Cố lên nhé!'),
(3, 3, 'Game gì vậy?'),
(3, 4, 'Cho chơi cùng với.');

INSERT INTO friends(user_id, friend_id, status) VALUES
(1, 2, 'accepted'),
(1, 3, 'pending'),
(2, 4, 'accepted'),
(3, 1, 'accepted'),
(4, 1, 'pending');

INSERT INTO likes(user_id, post_id) VALUES
(2, 1),
(3, 1),
(4, 1),
(1, 2),
(1, 3),
(2, 3),
(4, 5);

-- F01
DELIMITER //
CREATE PROCEDURE register(
	IN username_IN varchar(50),
    IN password_IN varchar(255),
    email_IN varchar(100)
)

BEGIN
	IF EXISTS(
		SELECT 1 FROM USER
        WHERE username = username_IN
        OR email = email_IN
    ) THEN 
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'Thông tin đã tồn tại';
	ELSE 
		INSERT INTO USER(username, password, email)
        VALUES(
			username_IN,
            password_IN,
            email_IN
		);
    END IF;
END //
DELIMITER ;

-- F02
DELIMITER //
	CREATE PROCEDURE NewPost(
		IN user_id_IN INT,
        IN content_IN TEXT,
        IN like_count_IN INT,
        IN comment_count_IN INT
)
BEGIN
	INSERT INTO USER(user_id, content, like_count, comment_count )
    VALUES (user_id_IN, 	
			content_IN, 
            like_count_IN, 
            comment_count_IN);
END //
DELIMITER ;

-- F03
DELIMITER //
CREATE Trigger like_this_post
AFTER INSERT ON Posts
FOR EACH ROW
BEGIN
	UPDATE posts
    SET like_count = like_count + 1
    WHERE post_id = NEW.post_id;
END //
DELIMITER ;

DELIMITER //
CREATE Trigger unlike_this_post
AFTER DELETE ON Posts
FOR EACH ROW
BEGIN
	UPDATE posts
    SET like_count = like_count - 1
    WHERE post_id = OLD.post_id;
END //
DELIMITER ;

-- F04
ALTER TABLE friends
ADD CONSTRAINT unique_friend UNIQUE(user_id, friend_id);

DELIMITER //
CREATE TRIGGER Add_Friend
AFTER INSERT ON friends
FOR EACH ROW
BEGIN
	IF EXISTS (
		SELECT 1 FROM friends
        WHERE user_id = NEW.friend_id
        AND friend_id = NEW.user_id
        ) THEN 
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Đã gửi lời mời kết bạn rồi';
    END IF;
END //
DELIMITER ;

-- F05
DELIMITER //
CREATE PROCEDURE Acp_Friend(
	IN friendship_id_IN INT,
    IN status_IN VARCHAR(20)
)
BEGIN 
	IF status_IN = 'accepted' THEN
		UPDATE friends
        SET status = 'accepted'
        WHERE friendship_id = friendship_id_IN;
	ELSEIF status_IN = 'cancel' THEN
		DELETE FROM friends
        WHERE friendship_id = friendship_id_IN;
	END IF;
END //
DELIMITER ;

-- F06
CREATE VIEW show_user_in4 AS
SELECT
    u.username,
    u.email
FROM user u;

-- F07
ALTER TABLE posts
ADD FULLTEXT(content);
SELECT *
FROM Posts
WHERE MATCH(content)
AGAINST('mysql');

-- F08
CREATE VIEW report_user_act AS
SELECT 
	u.user_id ,
    username,
    COUNT(DISTINCT p.post_id) AS total_post,
    COUNT(DISTINCT l.like_id) AS total_like,
    COUNT(DISTINCT c.comment_id) AS total_commnets
FROM user u
LEFT JOIN posts p ON u.user_id = p.user_id
LEFT JOIN likes l ON u.user_id = l.user_id
LEFT JOIN comments c ON c.user_id = c.user_id
GROUP BY u.user_id;

DELIMITER //
CREATE PROCEDURE Report_act(
	IN user_id_IN INT
)
BEGIN
	SELECT *
    FROM report_user_act
    WHERE user_id = user_id_IN;
END //
DELIMITER ;

-- F09
DELIMITER //
CREATE PROCEDURE SuggestFriends(IN p_user_id INT)
BEGIN
    WITH mutual_friends AS (
        SELECT DISTINCT f2.friend_id AS suggested_friend
        FROM friends f1
        JOIN friends f2
            ON f1.friend_id = f2.user_id
        WHERE f1.user_id = p_user_id
          AND f2.friend_id != p_user_id
    )
    SELECT 
        u.user_id,
        u.username
    FROM mutual_friends mf
    JOIN USER u
        ON mf.suggested_friend = u.user_id;
END //
DELIMITER ;

-- F10
ALTER TABLE comments
DROP FOREIGN KEY comments_ibfk_2;
ALTER TABLE comments
ADD CONSTRAINT fk_comment_post
FOREIGN KEY(post_id)
REFERENCES posts(post_id)
ON DELETE CASCADE;

ALTER TABLE likes
DROP FOREIGN KEY likes_ibfk_2;
ALTER TABLE likes
ADD CONSTRAINT fk_like_post
FOREIGN KEY(post_id)
REFERENCES posts(post_id)
ON DELETE CASCADE;

DELIMITER //
CREATE PROCEDURE DeletePost(
    IN p_post_id INT,
    IN p_user_id INT
)
BEGIN
    START TRANSACTION;
    DELETE FROM posts
    WHERE post_id = p_post_id
      AND user_id = p_user_id;
    COMMIT;
END //

DELIMITER ;

-- F11
DELIMITER //
CREATE PROCEDURE DeleteUser(
    IN p_user_id INT
)
BEGIN
    START TRANSACTION;

    DELETE FROM likes
    WHERE user_id = p_user_id;

    DELETE FROM comments
    WHERE user_id = p_user_id;
    DELETE FROM friends
    WHERE user_id = p_user_id
       OR friend_id = p_user_id;
    DELETE FROM posts
    WHERE user_id = p_user_id;
    DELETE FROM USER
    WHERE user_id = p_user_id;
    COMMIT;
END //

DELIMITER ;