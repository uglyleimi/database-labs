
CREATE DATABASE IF NOT EXISTS netflix CHARACTER SET utf8mb4;
USE netflix;


DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS ratings;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS movie_trivia;
DROP TABLE IF EXISTS movie_cast;
DROP TABLE IF EXISTS movie_genres;
DROP TABLE IF EXISTS movies;
DROP TABLE IF EXISTS persons;
DROP TABLE IF EXISTS countries;
DROP TABLE IF EXISTS genres;


CREATE TABLE genres (
    genre_id INT AUTO_INCREMENT PRIMARY KEY,
    name     VARCHAR(50) NOT NULL UNIQUE
) ENGINE = INNODB;

CREATE TABLE countries (
    country_id INT AUTO_INCREMENT PRIMARY KEY,
    name       VARCHAR(50) NOT NULL UNIQUE
) ENGINE = INNODB;

CREATE TABLE persons (
    person_id  INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name  VARCHAR(50) NOT NULL
) ENGINE = INNODB;

CREATE TABLE movies (
    movie_id     INT AUTO_INCREMENT PRIMARY KEY,
    title        VARCHAR(100) NOT NULL,
    description  TEXT,
    release_year INT NOT NULL,
    country_id   INT,
    FOREIGN KEY (country_id) REFERENCES countries(country_id)
) ENGINE = INNODB;

CREATE TABLE movie_genres (
    movie_id INT NOT NULL,
    genre_id INT NOT NULL,
    PRIMARY KEY (movie_id, genre_id),
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id),
    FOREIGN KEY (genre_id) REFERENCES genres(genre_id)
) ENGINE = INNODB;

CREATE TABLE movie_cast (
    movie_id       INT NOT NULL,
    person_id      INT NOT NULL,
    character_name VARCHAR(100),
    PRIMARY KEY (movie_id, person_id),
    FOREIGN KEY (movie_id)  REFERENCES movies(movie_id),
    FOREIGN KEY (person_id) REFERENCES persons(person_id)
) ENGINE = INNODB;

CREATE TABLE movie_trivia (
    trivia_id INT AUTO_INCREMENT PRIMARY KEY,
    movie_id  INT NOT NULL,
    fact_text TEXT NOT NULL,
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id)
) ENGINE = INNODB;

CREATE TABLE users (
    user_id  INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50)  NOT NULL UNIQUE,
    email    VARCHAR(100) NOT NULL
) ENGINE = INNODB;

CREATE TABLE ratings (
    rating_id INT AUTO_INCREMENT PRIMARY KEY,
    movie_id  INT NOT NULL,
    user_id   INT NOT NULL,
    score     INT NOT NULL CHECK (score BETWEEN 1 AND 10),
    UNIQUE (movie_id, user_id),
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id),
    FOREIGN KEY (user_id)  REFERENCES users(user_id)
) ENGINE = INNODB;

CREATE TABLE reviews (
    review_id   INT AUTO_INCREMENT PRIMARY KEY,
    movie_id    INT NOT NULL,
    user_id     INT NOT NULL,
    review_text TEXT NOT NULL,
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id),
    FOREIGN KEY (user_id)  REFERENCES users(user_id)
) ENGINE = INNODB;


CREATE INDEX idx_movies_year        ON movies(release_year);
CREATE INDEX idx_movies_title       ON movies(title);
CREATE INDEX idx_persons_lastname   ON persons(last_name);
CREATE INDEX idx_ratings_score      ON ratings(score);
CREATE UNIQUE INDEX idx_users_email ON users(email);


INSERT INTO genres (genre_id, name) VALUES
 (1, 'Sci-Fi'), (2, 'Drama'), (3, 'Comedy'), (4, 'Action'), (5, 'Horror'),
 (6, 'Thriller'), (7, 'Romance'), (8, 'Animation'), (9, 'Fantasy'), (10, 'Crime');

INSERT INTO countries (country_id, name) VALUES
 (1, 'USA'), (2, 'UK'), (3, 'Ukraine'), (4, 'France'), (5, 'Japan'),
 (6, 'Germany'), (7, 'Canada'), (8, 'Italy'), (9, 'Spain'), (10, 'South Korea');

INSERT INTO persons (person_id, first_name, last_name) VALUES
 (1, 'Christopher', 'Nolan'),
 (2, 'Leonardo', 'DiCaprio'),
 (3, 'Cillian', 'Murphy'),
 (4, 'Brad', 'Pitt'),
 (5, 'Keanu', 'Reeves'),
 (6, 'Ryan', 'Reynolds'),
 (7, 'Margot', 'Robbie'),
 (8, 'Matthew', 'McConaughey'),
 (9, 'Anne', 'Hathaway'),
 (10, 'Edward', 'Norton'),
 (11, 'Carrie-Anne', 'Moss'),
 (12, 'Ryan', 'Gosling'),
 (13, 'Emma', 'Stone'),
 (14, 'Robert', 'Downey Jr.'),
 (15, 'Emily', 'Blunt');

INSERT INTO movies (movie_id, title, description, release_year, country_id) VALUES
 (1, 'Inception', 'A thief steals secrets through dreams.', 2010, 1),
 (2, 'Oppenheimer', 'Story of J. Robert Oppenheimer.', 2023, 1),
 (3, 'Matrix', 'A computer hacker learns about reality.', 1999, 1),
 (4, 'Fight Club', 'An unfulfilled worker forms a club.', 1999, 1),
 (5, 'Interstellar', 'A team of explorers travel through a wormhole.', 2014, 1),
 (6, 'Free Guy', 'A bank teller discovers he is a background character in a video game.', 2021, 1),
 (7, 'Barbie', 'Barbie leaves Barbieland and explores the real world.', 2023, 1),
 (8, 'Don''t Look Up', 'Two astronomers try to warn humanity about a comet.', 2021, 1),
 (9, 'La La Land', 'A pianist and an actress chase their dreams in Los Angeles.', 2016, 1),
 (10, 'The Dark Knight', 'Batman faces the Joker in Gotham City.', 2008, 1),
 (11, 'Parasite', 'A poor family schemes to infiltrate a wealthy household.', 2019, 10),
 (12, 'Amelie', 'A shy waitress secretly improves the lives of people around her.', 2001, 4),
 (13, 'Spirited Away', 'A girl enters a world of spirits to save her parents.', 2001, 5),
 (14, 'The Gentlemen', 'An American expat tries to sell his cannabis empire in London.', 2019, 2),
 (15, 'Cyborgs', 'Ukrainian soldiers defend the Donetsk airport.', 2017, 3);

INSERT INTO movie_genres (movie_id, genre_id) VALUES
 (1, 1), (2, 2), (3, 1), (4, 2), (5, 1),
 (6, 3), (7, 3), (8, 3), (9, 7), (10, 4),
 (11, 6), (12, 7), (13, 8), (14, 10), (15, 2);

INSERT INTO movie_cast (movie_id, person_id, character_name) VALUES
 (1, 2, 'Cobb'),
 (1, 3, 'Fischer'),
 (2, 3, 'Oppenheimer'),
 (2, 14, 'Strauss'),
 (3, 5, 'Neo'),
 (3, 11, 'Trinity'),
 (4, 4, 'Tyler Durden'),
 (4, 10, 'Narrator'),
 (5, 8, 'Cooper'),
 (5, 9, 'Brand'),
 (6, 6, 'Guy'),
 (7, 7, 'Barbie'),
 (7, 12, 'Ken'),
 (8, 2, 'Dr. Randall Mindy'),
 (9, 13, 'Mia');

INSERT INTO movie_trivia (trivia_id, movie_id, fact_text) VALUES
 (1, 1, 'Nolan spent 10 years writing the script.'),
 (2, 2, 'The Trinity test was recreated without CGI.'),
 (3, 3, 'Keanu Reeves trained for months for fight scenes.'),
 (4, 4, 'Brad Pitt and Edward Norton learned how to make soap.'),
 (5, 5, 'Physicist Kip Thorne worked on science accuracy.'),
 (6, 6, 'The film was shot in Boston.'),
 (7, 7, 'Production used so much pink paint that it was reported to cause a shortage.'),
 (8, 9, 'The leads performed their own singing and dancing.'),
 (9, 10, 'Heath Ledger kept a diary while preparing to play the Joker.'),
 (10, 11, 'It was the first non-English film to win Best Picture at the Oscars.'),
 (11, 12, 'The film was shot mostly in Montmartre in Paris.'),
 (12, 13, 'It won the Academy Award for Best Animated Feature.');

INSERT INTO users (user_id, username, email) VALUES
 (1, 'user1', 'user1@gmail.com'),
 (2, 'user2', 'user2@gmail.com'),
 (3, 'user3', 'user3@gmail.com'),
 (4, 'user4', 'user4@gmail.com'),
 (5, 'user5', 'user5@gmail.com'),
 (6, 'user6', 'user6@gmail.com'),
 (7, 'user7', 'user7@gmail.com'),
 (8, 'user8', 'user8@gmail.com'),
 (9, 'user9', 'user9@gmail.com'),
 (10, 'user10', 'user10@gmail.com'),
 (11, 'user11', 'user11@gmail.com'),
 (12, 'user12', 'user12@gmail.com');

INSERT INTO ratings (rating_id, movie_id, user_id, score) VALUES
 (1, 1, 1, 10),
 (2, 2, 2, 9),
 (3, 3, 3, 10),
 (4, 4, 4, 8),
 (5, 6, 1, 9),
 (6, 6, 2, 8),
 (7, 6, 3, 9),
 (8, 6, 4, 8),
 (9, 6, 5, 9),
 (10, 6, 6, 8),
 (11, 7, 1, 7),
 (12, 7, 2, 8),
 (13, 7, 3, 7),
 (14, 8, 1, 9),
 (15, 8, 2, 8);

INSERT INTO reviews (review_id, movie_id, user_id, review_text) VALUES
 (1, 1, 1, 'Great movie!'),
 (2, 2, 2, 'Very intense.'),
 (3, 3, 3, 'A classic sci-fi.'),
 (4, 4, 4, 'Awesome plot twist.'),
 (5, 6, 1, 'Very fun!'),
 (6, 6, 2, 'Great idea.'),
 (7, 6, 3, 'Ryan is hilarious.'),
 (8, 6, 4, 'Good for the whole family.'),
 (9, 6, 5, 'Loved it.'),
 (10, 6, 6, 'Solid comedy.'),
 (11, 7, 1, 'Colorful and clever.'),
 (12, 7, 2, 'Funny.'),
 (13, 7, 3, 'Nice satire.'),
 (14, 8, 1, 'Dark humor.'),
 (15, 8, 2, 'Timely.');
