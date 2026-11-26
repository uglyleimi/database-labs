USE netflix;

-- ==========================================================
-- 1. НОВА ТАБЛИЦЯ movie_awards (1:M до movies без FOREIGN KEY — через тригери)
-- ==========================================================
DROP TABLE IF EXISTS movie_awards;
CREATE TABLE movie_awards (
    award_id    INT AUTO_INCREMENT PRIMARY KEY,
    movie_id    INT NOT NULL,
    award_name  VARCHAR(100) NOT NULL,
    award_code  VARCHAR(15) NOT NULL, -- перевірка формату тригером
    award_year  INT NOT NULL
) ENGINE = INNODB;

-- Таблиця-журнал для логування видалень із movies
DROP TABLE IF EXISTS deleted_movies_log;
CREATE TABLE deleted_movies_log (
    log_id           INT AUTO_INCREMENT PRIMARY KEY,
    deleted_movie_id INT,
    movie_title      VARCHAR(100),
    deleted_at       DATETIME
) ENGINE = INNODB;

DELIMITER //

-- Тригери цілісності для зв'язку 1:M (movies -> movie_awards) замість FOREIGN KEY
CREATE TRIGGER trg_awards_before_insert
BEFORE INSERT ON movie_awards
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM movies WHERE movie_id = NEW.movie_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Integrity Error: movie_id does not exist in movies!';
    END IF;
END //

CREATE TRIGGER trg_awards_before_update
BEFORE UPDATE ON movie_awards
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT 1 FROM movies WHERE movie_id = NEW.movie_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Integrity Error: movie_id does not exist in movies!';
    END IF;
END //

CREATE TRIGGER trg_movies_before_delete_check_awards
BEFORE DELETE ON movies
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM movie_awards WHERE movie_id = OLD.movie_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Integrity Error: Cannot delete movie that has awards!';
    END IF;
END //

-- ==========================================================
-- 2. ТРИ ДОВІЛЬНІ ТРИГЕРИ
-- ==========================================================

-- Тригер 1: Таблиця-журнал при видаленні даних із movies
CREATE TRIGGER trg_log_movie_delete
AFTER DELETE ON movies
FOR EACH ROW
BEGIN
    INSERT INTO deleted_movies_log (deleted_movie_id, movie_title, deleted_at)
    VALUES (OLD.movie_id, OLD.title, NOW());
END //

-- Тригер 2: Заборонити будь-яку модифікацію даних в таблиці countries
CREATE TRIGGER trg_forbid_update_countries
BEFORE UPDATE ON countries
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Modification of countries table is forbidden!';
END //

-- Тригер 3: Формат вводу для award_code: 2 букви (крім M і R) + '-' + 3 цифри + '-' + 2 цифри
CREATE TRIGGER trg_check_award_code_format
BEFORE INSERT ON movie_awards
FOR EACH ROW
BEGIN
    IF NEW.award_code NOT REGEXP '^[A-LN-QS-Za-ln-qs-z]{2}-[0-9]{3}-[0-9]{2}$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Format Error: award_code must match [no M,R]{2}-000-00 (e.g. AB-123-45)';
    END IF;
END //

-- ==========================================================
-- 3. КОРИСТУВАЦЬКА ФУНКЦІЯ + ПРОЦЕДУРА, ЯКА ЇЇ ВИКЛИКАЄ
-- ==========================================================

-- Функція шукає середній рік випуску фільмів (AVG)
CREATE FUNCTION fn_get_avg_release_year()
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE avg_year DECIMAL(10,2);
    SELECT AVG(release_year) INTO avg_year FROM movies;
    RETURN IFNULL(avg_year, 0);
END //

-- Процедура викликає функцію у SELECT
CREATE PROCEDURE proc_get_movies_stats()
BEGIN
    SELECT 
        COUNT(*) AS total_movies,
        fn_get_avg_release_year() AS average_release_year;
END //

-- ==========================================================
-- 4. ЗБЕРЕЖЕНІ ПРОЦЕДУРИ (Вставка, M:M, Пакетна Noname+№)
-- ==========================================================

-- Процедура 1: Параметризована вставка нового фільму
CREATE PROCEDURE proc_insert_movie(
    IN p_title VARCHAR(100),
    IN p_description TEXT,
    IN p_release_year INT,
    IN p_country_id INT
)
BEGIN
    INSERT INTO movies (title, description, release_year, country_id)
    VALUES (p_title, p_description, p_release_year, p_country_id);
    SELECT LAST_INSERT_ID() AS new_movie_id;
END //

-- Процедура 2: Реалізація зв'язку M:M (вставка в movie_genres за текстовими назвами)
CREATE PROCEDURE proc_link_movie_genre(
    IN p_movie_title VARCHAR(100),
    IN p_genre_name VARCHAR(50)
)
BEGIN
    DECLARE v_movie_id INT;
    DECLARE v_genre_id INT;

    SELECT movie_id INTO v_movie_id FROM movies WHERE title = p_movie_title LIMIT 1;
    SELECT genre_id INTO v_genre_id FROM genres WHERE name = p_genre_name LIMIT 1;

    IF v_movie_id IS NULL OR v_genre_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Movie title or Genre name not found!';
    ELSE
        INSERT IGNORE INTO movie_genres (movie_id, genre_id) VALUES (v_movie_id, v_genre_id);
        SELECT v_movie_id AS linked_movie_id, v_genre_id AS linked_genre_id;
    END IF;
END //

-- Процедура 3: Пакетна вставка 10 стрічок у форматі Noname1..Noname10 у таблицю genres
CREATE PROCEDURE proc_insert_10_nonames()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 10 DO
        INSERT INTO genres (name) VALUES (CONCAT('Noname', i));
        SET i = i + 1;
    END WHILE;
    SELECT '10 Noname genres inserted successfully' AS result;
END //

-- ==========================================================
-- 5. ПРОЦЕДУРА З КУРСОРОМ ТА ДИНАМІЧНИМ SQL
-- ==========================================================
CREATE PROCEDURE proc_split_movies_cursor()
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE v_id INT;
    DECLARE v_title VARCHAR(100);
    DECLARE v_desc TEXT;
    DECLARE v_year INT;
    DECLARE v_country INT;
    DECLARE v_stamp VARCHAR(20);
    DECLARE v_tbl1 VARCHAR(64);
    DECLARE v_tbl2 VARCHAR(64);

    DECLARE cur_movies CURSOR FOR 
        SELECT movie_id, title, description, release_year, country_id FROM movies;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    SET v_stamp = DATE_FORMAT(NOW(), '%Y%m%d_%H%i%s');
    SET v_tbl1 = CONCAT('movies_copy1_', v_stamp);
    SET v_tbl2 = CONCAT('movies_copy2_', v_stamp);

    -- Динамічно створюємо 2 таблиці зі структурою ідентичною до movies
    SET @sql1 = CONCAT('CREATE TABLE ', v_tbl1, ' LIKE movies');
    PREPARE stmt1 FROM @sql1;
    EXECUTE stmt1;
    DEALLOCATE PREPARE stmt1;

    SET @sql2 = CONCAT('CREATE TABLE ', v_tbl2, ' LIKE movies');
    PREPARE stmt2 FROM @sql2;
    EXECUTE stmt2;
    DEALLOCATE PREPARE stmt2;

    OPEN cur_movies;
    read_loop: LOOP
        FETCH cur_movies INTO v_id, v_title, v_desc, v_year, v_country;
        IF done THEN
            LEAVE read_loop;
        END IF;

        IF RAND() < 0.5 THEN
            SET @ins = CONCAT('INSERT INTO ', v_tbl1, ' VALUES (?, ?, ?, ?, ?)');
        ELSE
            SET @ins = CONCAT('INSERT INTO ', v_tbl2, ' VALUES (?, ?, ?, ?, ?)');
        END IF;

        SET @p1 = v_id, @p2 = v_title, @p3 = v_desc, @p4 = v_year, @p5 = v_country;
        PREPARE stmt_ins FROM @ins;
        EXECUTE stmt_ins USING @p1, @p2, @p3, @p4, @p5;
        DEALLOCATE PREPARE stmt_ins;
    END LOOP;
    CLOSE cur_movies;

    SELECT v_tbl1 AS created_table_1, v_tbl2 AS created_table_2;
END //

DELIMITER ;