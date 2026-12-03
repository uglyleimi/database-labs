
INSERT INTO genres (name) VALUES ('Sci-Fi'), ('Drama'), ('Comedy'), ('Action'), ('Horror');


INSERT INTO countries (name) VALUES ('USA'), ('UK'), ('Ukraine'), ('France'), ('Japan');


INSERT INTO persons (first_name, last_name) VALUES
('Christopher', 'Nolan'),
('Leonardo', 'DiCaprio'),
('Cillian', 'Murphy'),
('Brad', 'Pitt'),
('Keanu', 'Reeves');


INSERT INTO movies (title, description, release_year, country_id) VALUES
('Inception', 'A thief steals secrets through dreams.', 2010, 1),
('Oppenheimer', 'Story of J. Robert Oppenheimer.', 2023, 1),
('Matrix', 'A computer hacker learns about reality.', 1999, 1),
('Fight Club', 'An unfulfilled worker forms a club.', 1999, 1),
('Interstellar', 'A team of explorers travel through a wormhole.', 2014, 1);


INSERT INTO movie_genres (movie_id, genre_id) VALUES (1, 1), (2, 2), (3, 1), (4, 2), (5, 1);

INSERT INTO movie_cast (movie_id, person_id, character_name) VALUES
(1, 2, 'Cobb'),
(1, 3, 'Fischer'),
(2, 3, 'Oppenheimer'),
(4, 4, 'Tyler Durden'),
(3, 5, 'Neo');


INSERT INTO movie_trivia (movie_id, fact_text) VALUES
(1, 'Nolan spent 10 years writing the script.'),
(2, 'No CGI was used for the Trinity explosion.'),
(3, 'Keanu Reeves trained for months for fight scenes.'),
(4, 'Brad Pitt and Edward Norton learned how to make soap.'),
(5, 'Dr. Kip Thorne worked on science accuracy.');

INSERT INTO users (username, email) VALUES
('user1', 'user1@gmail.com'),
('user2', 'user2@gmail.com'),
('user3', 'user3@gmail.com'),
('user4', 'user4@gmail.com'),
('user5', 'user5@gmail.com');


INSERT INTO ratings (movie_id, user_id, score) VALUES
(1, 1, 10),
(2, 2, 9),
(3, 3, 10),
(4, 4, 8),
(5, 5, 10);


INSERT INTO reviews (movie_id, user_id, review_text) VALUES
(1, 1, 'Great movie!'),
(2, 2, 'Very intense.'),
(3, 3, 'A classic sci-fi.'),
(4, 4, 'Awesome plot twist.'),
(5, 5, 'Visually stunning.');
