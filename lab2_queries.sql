USE netflix;


INSERT INTO persons (first_name, last_name) VALUES
('Ryan', 'Reynolds'),
('Margot', 'Robbie');

INSERT INTO movies (title, description, release_year, country_id) VALUES
('Free Guy', 'A bank teller discovers he is a background character in a video game.', 2021, 1),
('Barbie', 'Barbie leaves Barbieland and explores the real world.', 2023, 1),
('Don''t Look Up', 'Two astronomers try to warn humanity about a comet.', 2021, 1);

INSERT INTO movie_genres (movie_id, genre_id) VALUES (6, 3), (6, 4), (7, 3), (8, 3);

INSERT INTO movie_cast (movie_id, person_id, character_name) VALUES
(6, 6, 'Guy'),
(7, 7, 'Barbie'),
(8, 2, 'Dr. Randall Mindy');

INSERT INTO users (username, email) VALUES ('user6', 'user6@gmail.com');

INSERT INTO ratings (movie_id, user_id, score) VALUES
(6,1,9),(6,2,8),(6,3,9),(6,4,8),(6,5,9),(6,6,8),
(7,1,7),(7,2,8),(7,3,7),
(8,1,9),(8,2,8);

INSERT INTO reviews (movie_id, user_id, review_text) VALUES
(6,1,'Very fun!'),(6,2,'Great idea.'),(6,3,'Ryan is hilarious.'),
(6,4,'Good for the whole family.'),(6,5,'Loved it.'),(6,6,'Solid comedy.'),
(7,1,'Colorful and clever.'),(7,2,'Funny.'),(7,3,'Nice satire.'),
(8,1,'Dark humor.'),(8,2,'Timely.');




SELECT m.movie_id, m.title, m.release_year, AVG(r.score) AS avg_score
FROM movies m
JOIN movie_genres mg ON mg.movie_id = m.movie_id
JOIN genres g        ON g.genre_id  = mg.genre_id
JOIN ratings r       ON r.movie_id  = m.movie_id
WHERE g.name = 'Comedy' AND m.release_year > 2020
GROUP BY m.movie_id, m.title, m.release_year
HAVING AVG(r.score) > 8.0;


SELECT m.movie_id, m.title,
       COALESCE(rv.reviews_count, 0) AS reviews_count,
       rt.avg_score
FROM movies m
LEFT JOIN (SELECT movie_id, COUNT(*) AS reviews_count
           FROM reviews GROUP BY movie_id) rv ON rv.movie_id = m.movie_id
LEFT JOIN (SELECT movie_id, AVG(score) AS avg_score
           FROM ratings GROUP BY movie_id) rt ON rt.movie_id = m.movie_id
ORDER BY m.movie_id;


SELECT m.movie_id, m.title, rv.reviews_count, rt.avg_score
FROM movies m
JOIN (SELECT movie_id, COUNT(*) AS reviews_count
      FROM reviews GROUP BY movie_id HAVING COUNT(*) > 5) rv ON rv.movie_id = m.movie_id
JOIN (SELECT movie_id, AVG(score) AS avg_score
      FROM ratings GROUP BY movie_id HAVING AVG(score) > 7.5) rt ON rt.movie_id = m.movie_id;


SELECT CONCAT(p.first_name, ' ', p.last_name) AS actor,
       mc.character_name,
       m.title,
       m.description
FROM movie_cast mc
JOIN persons p ON p.person_id = mc.person_id
JOIN movies  m ON m.movie_id  = mc.movie_id
ORDER BY m.movie_id, p.person_id;
