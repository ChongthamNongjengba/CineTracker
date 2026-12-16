use hr;

CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    email_address VARCHAR(100) NOT NULL UNIQUE,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    account_creation_date DATE NOT NULL DEFAULT (CURRENT_DATE)
);

CREATE TABLE Studio (
    studio_id INT PRIMARY KEY AUTO_INCREMENT,
    corporate_name VARCHAR(100) NOT NULL,
    year_founded INT CHECK (year_founded >= 1800),
    hq_city VARCHAR(50),
    hq_country VARCHAR(50)
);

CREATE TABLE Movie (
    movie_id INT PRIMARY KEY AUTO_INCREMENT,
    studio_id INT NOT NULL,
    original_title VARCHAR(150) NOT NULL,
    theatrical_release_year INT CHECK (theatrical_release_year >= 1888),
    runtime_minutes INT NOT NULL CHECK (runtime_minutes > 0),
    plot_synopsis TEXT,
    release_status VARCHAR(20) NOT NULL CHECK (release_status IN ('Released', 'PostProduction', 'In Production', 'Announced')),
    FOREIGN KEY (studio_id) REFERENCES Studio(studio_id)
);

CREATE TABLE Movie_Language (
    movie_id INT NOT NULL,
    language_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (movie_id, language_name),
    FOREIGN KEY (movie_id) REFERENCES Movie(movie_id) ON DELETE CASCADE
);

CREATE TABLE Review (
    review_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    movie_id INT NOT NULL,
    star_rating INT NOT NULL CHECK (star_rating BETWEEN 1 AND 5),
    review_content TEXT,
    timestamp_posted TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    spoiler_warning_flag BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (movie_id) REFERENCES Movie(movie_id) ON DELETE CASCADE
);

CREATE TABLE Watchlist (
    list_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    list_title VARCHAR(100) NOT NULL,
    date_created DATE NOT NULL DEFAULT (CURRENT_DATE),
    privacy_status VARCHAR(10) NOT NULL DEFAULT 'Private' CHECK (privacy_status IN ('Public', 'Private')),
    last_modified_date DATE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

CREATE TABLE Login_Session (
    user_id INT NOT NULL,
    session_timestamp TIMESTAMP NOT NULL,
    ipv4_address VARCHAR(15) NOT NULL,
    device_operating_system VARCHAR(50),
    browser_type VARCHAR(50),
    PRIMARY KEY (user_id, session_timestamp),
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

CREATE TABLE Actor (
    actor_id INT PRIMARY KEY AUTO_INCREMENT,
    legal_first_name VARCHAR(50) NOT NULL,
    legal_last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE,
    active_status BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE Director (
    director_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    country_of_origin VARCHAR(50)
);

CREATE TABLE Genre (
    genre_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    thematic_description VARCHAR(255)
);

CREATE TABLE Movie_Director (
    movie_id INT NOT NULL,
    director_id INT NOT NULL,
    PRIMARY KEY (movie_id, director_id),
    FOREIGN KEY (movie_id) REFERENCES Movie(movie_id) ON DELETE CASCADE,
    FOREIGN KEY (director_id) REFERENCES Director(director_id) ON DELETE CASCADE
);

CREATE TABLE Movie_Actor (
    movie_id INT NOT NULL,
    actor_id INT NOT NULL,
    character_role_name VARCHAR(100),
    screen_time_minutes INT CHECK (screen_time_minutes >= 0),
    PRIMARY KEY (movie_id, actor_id),
    FOREIGN KEY (movie_id) REFERENCES Movie(movie_id) ON DELETE CASCADE,
    FOREIGN KEY (actor_id) REFERENCES Actor(actor_id) ON DELETE CASCADE
);

CREATE TABLE Watchlist_Movie (
    list_id INT NOT NULL,
    movie_id INT NOT NULL,
    date_added_to_list DATE NOT NULL DEFAULT (CURRENT_DATE),
    PRIMARY KEY (list_id, movie_id),
    FOREIGN KEY (list_id) REFERENCES Watchlist(list_id) ON DELETE CASCADE,
    FOREIGN KEY (movie_id) REFERENCES Movie(movie_id) ON DELETE CASCADE
);

CREATE TABLE Movie_Genre (
    movie_id INT NOT NULL,
    genre_id INT NOT NULL,
    PRIMARY KEY (movie_id, genre_id),
    FOREIGN KEY (movie_id) REFERENCES Movie(movie_id) ON DELETE CASCADE,
    FOREIGN KEY (genre_id) REFERENCES Genre(genre_id) ON DELETE CASCADE
);

INSERT INTO Users (username, email_address, first_name, last_name, account_creation_date) 
VALUES ('cinephile99', 'cine99@email.com', 'Aarav', 'Sharma', '2026-10-01');

INSERT INTO Studio (corporate_name, year_founded, hq_city, hq_country) 
VALUES ('Warner Bros', 1923, 'Burbank', 'USA');

INSERT INTO Movie (studio_id, original_title, theatrical_release_year, runtime_minutes, plot_synopsis, release_status) 
VALUES (1, 'Inception', 2010, 148, 'A thief steals corporate secrets through dream-sharing technology.', 'Released');

INSERT INTO Actor (legal_first_name, legal_last_name, date_of_birth, active_status) 
VALUES ('Leonardo', 'DiCaprio', '1974-11-11', TRUE);

INSERT INTO Movie_Actor (movie_id, actor_id, character_role_name, screen_time_minutes) 
VALUES (1, 1, 'Cobb', 110);

INSERT INTO Review (user_id, movie_id, star_rating, review_content) 
VALUES (1, 1, 5, 'An absolute masterpiece of modern cinema.');

SELECT u.username, m.original_title, r.star_rating, r.review_content
FROM Review r
JOIN Users u ON r.user_id = u.user_id
JOIN Movie m ON r.movie_id = m.movie_id
WHERE u.username = 'cinephile99';

SELECT m.original_title, a.legal_first_name, a.legal_last_name, ma.character_role_name
FROM Movie_Actor ma
JOIN Movie m ON ma.movie_id = m.movie_id
JOIN Actor a ON ma.actor_id = a.actor_id
WHERE m.original_title = 'Inception';


DELIMITER //
CREATE PROCEDURE ListMoviesByStudio(IN p_studio_id INT)
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_title VARCHAR(150);
    DECLARE movie_list TEXT DEFAULT '';
    DECLARE movie_cursor CURSOR FOR
        SELECT original_title FROM Movie WHERE studio_id = p_studio_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error: Unable to fetch movies for the given Studio ID.' AS Message;
    END;
    OPEN movie_cursor;
    read_loop: LOOP
        FETCH movie_cursor INTO v_title;
        IF done = 1 THEN
            LEAVE read_loop;
        END IF;
        IF movie_list = '' THEN
            SET movie_list = v_title;
        ELSE
            SET movie_list = CONCAT(movie_list, ', ', v_title);
        END IF;
    END LOOP;
    CLOSE movie_cursor;
    IF movie_list = '' THEN
        SELECT 'No movies found for this studio.' AS Studio_Movies;
    ELSE
        SELECT movie_list AS Studio_Movies;
    END IF;
END //
DELIMITER ;

CALL ListMoviesByStudio(1);

DELIMITER //
CREATE PROCEDURE GetTopRatedMovies()
BEGIN
    DECLARE done INT DEFAULT 0;
    DECLARE v_title VARCHAR(150);
    DECLARE v_rating DECIMAL(3,2);
    DECLARE top_movies TEXT DEFAULT '';

    DECLARE rating_cursor CURSOR FOR
        SELECT m.original_title, AVG(r.star_rating)
        FROM Movie m
        JOIN Review r ON m.movie_id = r.movie_id
        GROUP BY m.movie_id, m.original_title;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error: Failed to process top-rated movies.' AS Message;
    END;
    OPEN rating_cursor;
    read_loop: LOOP
        FETCH rating_cursor INTO v_title, v_rating;
        IF done = 1 THEN
            LEAVE read_loop;
        END IF;

        IF v_rating >= 4.0 THEN
            IF top_movies = '' THEN
                SET top_movies = CONCAT(v_title, ' (', v_rating, ')');
            ELSE
                SET top_movies = CONCAT(top_movies, ', ', v_title, ' (', v_rating, ')');
            END IF;
        END IF;
    END LOOP;
    CLOSE rating_cursor;
    IF top_movies = '' THEN
        SELECT 'No top-rated movies found.' AS Top_Rated_Movies;
    ELSE
        SELECT top_movies AS Top_Rated_Movies;
    END IF;
END //
DELIMITER ;

CALL GetTopRatedMovies();

DELIMITER //
CREATE PROCEDURE AddReview(
    IN p_user_id INT,
    IN p_movie_id INT,
    IN p_star_rating INT,
    IN p_review_content TEXT,
    OUT p_status VARCHAR(150)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_status = 'Error: Could not add review. Check User ID, Movie ID, and Rating (1-5).';
    END;

    INSERT INTO Review (user_id, movie_id, star_rating, review_content)
    VALUES (p_user_id, p_movie_id, p_star_rating, p_review_content);

    SET p_status = 'Review added successfully.';
END //
DELIMITER ;

CALL AddReview(1, 1, 5, 'Great plot and visuals.', @status);
SELECT @status;

CALL AddReview(999, 1, 5, 'Invalid user test.', @status);
SELECT @status;

DELIMITER //
CREATE PROCEDURE AddMovieToWatchlist(
    IN p_list_id INT,
    IN p_movie_id INT,
    OUT p_status VARCHAR(150)
)
BEGIN
    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        SET p_status = 'Error: This movie is already in the watchlist.';
    END;

    DECLARE EXIT HANDLER FOR 1452
    BEGIN
        SET p_status = 'Error: Invalid Watchlist ID or Movie ID.';
    END;

    INSERT INTO Watchlist_Movie (list_id, movie_id)
    VALUES (p_list_id, p_movie_id);

    UPDATE Watchlist
    SET last_modified_date = CURRENT_DATE
    WHERE list_id = p_list_id;

    SET p_status = 'Movie added to watchlist and modified date updated.';
END //
DELIMITER ;

INSERT INTO Watchlist (user_id, list_title, privacy_status) VALUES (1, 'Sci-Fi Favorites', 'Public');

CALL AddMovieToWatchlist(1, 1, @status);
SELECT @status;

CALL AddMovieToWatchlist(1, 1, @status);
SELECT @status;

DELIMITER //
CREATE FUNCTION GetMovieAvgRating(p_movie_id INT)
RETURNS DECIMAL(3,2)
READS SQL DATA
BEGIN
    DECLARE avg_rating DECIMAL(3,2);

    IF p_movie_id <= 0 THEN
        RETURN -1.00;
    END IF;

    SELECT IFNULL(AVG(star_rating), 0.00)
    INTO avg_rating
    FROM Review
    WHERE movie_id = p_movie_id;

    RETURN avg_rating;
END //
DELIMITER ;

SELECT original_title, GetMovieAvgRating(movie_id) AS Average_Rating
FROM Movie;

DELIMITER //
CREATE FUNCTION GetUserReviewCount(p_user_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE total_reviews INT;

    IF p_user_id <= 0 THEN
        RETURN -1;
    END IF;

    SELECT COUNT(*)
    INTO total_reviews
    FROM Review
    WHERE user_id = p_user_id;

    RETURN total_reviews;
END //
DELIMITER ;

SELECT username, GetUserReviewCount(user_id) AS Total_Reviews
FROM Users;

DELIMITER //
CREATE TRIGGER UpdateWatchlistModifiedDate
AFTER INSERT ON Watchlist_Movie
FOR EACH ROW
BEGIN
    UPDATE Watchlist
    SET last_modified_date = CURRENT_DATE
    WHERE list_id = NEW.list_id;
END //
DELIMITER ;

INSERT INTO Movie (studio_id, original_title, theatrical_release_year, runtime_minutes, plot_synopsis, release_status)
VALUES (1, 'Interstellar', 2014, 169, 'A team of explorers travel through a wormhole in space.', 'Released');

INSERT INTO Watchlist_Movie (list_id, movie_id) VALUES (1, 2);

SELECT list_id, list_title, last_modified_date FROM Watchlist WHERE list_id = 1;

DELIMITER //
CREATE TRIGGER ValidateReviewUpdate
BEFORE UPDATE ON Review
FOR EACH ROW
BEGIN
    IF NEW.star_rating < 1 OR NEW.star_rating > 5 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid Rating: Star rating must be between 1 and 5.';
    END IF;

    IF NEW.user_id <> OLD.user_id OR NEW.movie_id <> OLD.movie_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Error: Cannot change the User ID or Movie ID of an existing review.';
    END IF;
END //
DELIMITER ;

UPDATE Review SET star_rating = 8 WHERE review_id = 1;
