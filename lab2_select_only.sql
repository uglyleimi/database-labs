USE netflix;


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
