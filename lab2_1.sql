SELECT model, ram, screen, price
FROM Laptop
WHERE price > 1000
ORDER BY ram ASC, price DESC;

SELECT name
FROM Ships
WHERE class LIKE '%o'
  AND class NOT LIKE '%go';

SELECT Product.maker, Product.type, Laptop.speed, Laptop.hd
FROM Product
JOIN Laptop ON Product.model = Laptop.model
WHERE Laptop.hd >= 10;

SELECT DISTINCT maker
FROM Product
WHERE type = 'PC'
  AND maker <> ALL (
      SELECT maker
      FROM Product
      WHERE type = 'Laptop'
  );

SELECT DISTINCT p1.maker
FROM Product p1
JOIN PC ON p1.model = PC.model
WHERE PC.speed >= 750
  AND p1.maker IN (
      SELECT p2.maker
      FROM Product p2
      JOIN Laptop ON p2.model = Laptop.model
      WHERE Laptop.speed >= 750
  );

SELECT DATE_FORMAT(date, '%Y.%m.%d') AS formatted_date
FROM Income;

SELECT Product.maker
FROM Product
LEFT JOIN PC ON Product.model = PC.model
WHERE Product.type = 'PC'
GROUP BY Product.maker
HAVING COUNT(Product.model) = COUNT(PC.model);

SELECT DISTINCT p.maker,
       (SELECT AVG(l.screen)
        FROM Laptop l
        JOIN Product p2 ON l.model = p2.model
        WHERE p2.maker = p.maker) AS avg_screen
FROM Product p
WHERE p.type = 'Laptop';

SELECT i.point, i.date, i.inc,
       CASE WHEN o.out IS NULL THEN NULL ELSE o.out END AS `out`
FROM Income_o i
LEFT JOIN Outcome_o o ON i.point = o.point AND i.date = o.date
UNION
SELECT o.point, o.date,
       CASE WHEN i.inc IS NULL THEN NULL ELSE i.inc END AS inc,
       o.out
FROM Outcome_o o
LEFT JOIN Income_o i ON o.point = i.point AND o.date = i.date;

SELECT AVG(price) AS avg_price
FROM (
    SELECT PC.price
    FROM PC
    JOIN Product ON PC.model = Product.model
    WHERE Product.maker = 'A'
    UNION ALL
    SELECT Laptop.price
    FROM Laptop
    JOIN Product ON Laptop.model = Product.model
    WHERE Product.maker = 'A'
) AS all_prices;
