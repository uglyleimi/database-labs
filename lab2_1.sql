SELECT DISTINCT maker
FROM Product
WHERE type = 'PC'
  AND model NOT IN (
      SELECT model
      FROM PC
  );

SELECT AVG(speed) AS avg_speed
FROM Laptop
WHERE price > 1000;

SELECT DISTINCT Product.maker
FROM Product
JOIN PC ON Product.model = PC.model
WHERE PC.speed >= 450;

SELECT Product.maker, MAX(PC.price) AS max_price
FROM Product
JOIN PC ON Product.model = PC.model
GROUP BY Product.maker;

SELECT speed, AVG(price) AS avg_price
FROM PC
WHERE speed > 600
GROUP BY speed;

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

WITH AllModels AS (
    SELECT model, price FROM PC
    UNION ALL
    SELECT model, price FROM Laptop
    UNION ALL
    SELECT model, price FROM Printer
)
SELECT DISTINCT Product.maker
FROM Product
JOIN AllModels ON Product.model = AllModels.model
WHERE Product.type = 'Printer'
  AND Product.maker IN (
      SELECT p.maker
      FROM Product p
      JOIN PC ON p.model = PC.model
      WHERE PC.ram = (SELECT MIN(ram) FROM PC)
        AND PC.speed = (
            SELECT MAX(speed)
            FROM PC
            WHERE ram = (SELECT MIN(ram) FROM PC)
        )
  );

SELECT DISTINCT o.ship
FROM Outcomes o
JOIN Battles b ON o.battle = b.name
WHERE o.result = 'damaged'
  AND EXISTS (
      SELECT 1
      FROM Outcomes o2
      JOIN Battles b2 ON o2.battle = b2.name
      WHERE o2.ship = o.ship
        AND b2.date > b.date
  );

SELECT name
FROM Ships
WHERE name LIKE '% % %'
  AND name NOT LIKE '% % % %';

SELECT point, date, SUM(inc) AS inc, SUM(out_val) AS out_val
FROM (
    SELECT point, date, inc, 0 AS out_val FROM Income
    UNION ALL
    SELECT point, date, 0 AS inc, `out` AS out_val FROM Outcome
) t
GROUP BY point, date;