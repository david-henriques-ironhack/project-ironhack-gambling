USE ih_gambling;

/*Query 1*/
SELECT Title, FirstName, LastName, DateOfBirth
FROM customer;


/*Query 2*/
SELECT CustomerGroup, COUNT(*) as total
FROM customer
GROUP BY CustomerGroup;


/*Query 3*/
SELECT customer.*, account.CurrencyCode
FROM customer
LEFT JOIN account
  ON customer.CustID = account.CustID;


/*Query 4*/
SELECT DATE(STR_TO_DATE(betting.BetDate, '%d/%m/%Y')) AS Date, product.product AS Product, SUM(betting.Bet_Amt) AS Total_Bet_Amount
FROM betting
JOIN product 
	ON product.CLASSID = betting.ClassId 
    AND product.CATEGORYID = betting.CategoryId
GROUP BY Product, DATE(STR_TO_DATE(betting.BetDate, '%d/%m/%Y'))
ORDER BY Date;


/*Query 5*/
SELECT DATE(STR_TO_DATE(betting.BetDate, '%d/%m/%Y')) AS Date, product.product AS Product, SUM(betting.Bet_Amt) AS Total_Bet_Amount
FROM betting
JOIN product 
	ON product.CLASSID = betting.ClassId 
	AND product.CATEGORYID = betting.CategoryId
WHERE product.product = 'Sportsbook' 
	AND DATE(STR_TO_DATE(betting.BetDate, '%d/%m/%Y')) >= '2012-11-01'
GROUP BY Product, DATE(STR_TO_DATE(betting.BetDate, '%d/%m/%Y'))
ORDER BY Date;


/*Query 6*/
SELECT customer.CustId, product.product, account.CurrencyCode, customer.CustomerGroup, SUM(betting.Bet_Amt)   AS TotalBetAmount
FROM betting
JOIN product
  ON product.CLASSID = betting.ClassId AND product.CATEGORYID = betting.CategoryId
JOIN account
  ON account.AccountNo = betting.AccountNo
JOIN customer
  ON customer.CustId = account.CustId
WHERE STR_TO_DATE(betting.BetDate, '%d/%m/%Y') >= '2012-12-01'
GROUP BY
  product.product,
  account.CurrencyCode,
  customer.CustomerGroup,
  customer.CustId
ORDER BY
  product.product;

/*Query 7*/
SELECT customer.Title, customer.FirstName, customer.LastName, COALESCE(SUM(betting.Bet_Amt), 0) AS Total_Bet_Amount_November
FROM customer
LEFT JOIN account
	ON account.CustId = customer.CustId
LEFT JOIN betting
	ON betting.AccountNo = account.AccountNo
	AND STR_TO_DATE(betting.BetDate, '%d/%m/%Y') >= '2012-11-01'
	AND STR_TO_DATE(betting.BetDate, '%d/%m/%Y') <  '2012-12-01'
GROUP BY customer.CustId, customer.Title, customer.FirstName, customer.LastName
ORDER BY customer.LastName, customer.FirstName;


/*Query 8: Numbers of Product per Player*/
SELECT customer.FirstName, customer.LastName, COUNT(betting.Product) AS 'Numbers of Product'
FROM customer
LEFT JOIN account
	ON customer.CustId = account.CustId
LEFT JOIN betting
	ON account.AccountNo = betting.AccountNo
LEFT JOIN product
  ON product.CLASSID = betting.ClassId AND product.CATEGORYID = betting.CategoryId
GROUP BY customer.FirstName, customer.LastName
ORDER BY COUNT(betting.Product) DESC;


/*Query 8: Players who played Sportsbook and Vegas */
SELECT customer.Title, customer.FirstName, customer.LastName
FROM customer
JOIN account
	ON account.CustId = customer.CustId
JOIN betting
	ON betting.AccountNo = account.AccountNo
JOIN product
	ON product.CLASSID = betting.ClassId AND product.CATEGORYID = betting.CategoryId
GROUP BY customer.Title, customer.FirstName, customer.LastName
HAVING
  SUM(product.product = 'Sportsbook') > 0
  AND
  SUM(product.product = 'Vegas') > 0;
  
  
  /*Query 9*/
SELECT customer.Title, customer.FirstName, customer.LastName, SUM(betting.Bet_Amt)
FROM customer
JOIN account
	ON account.CustId = customer.CustId
JOIN betting
	ON betting.AccountNo = account.AccountNo
JOIN product
	ON product.CLASSID = betting.ClassId AND product.CATEGORYID = betting.CategoryId
WHERE betting.Bet_Amt > 0
GROUP BY customer.Title, customer.FirstName, customer.LastName
HAVING
	SUM(product.product = 'Sportsbook') > 0
    AND
	SUM(product.product <> 'Sportsbook') = 0;

/*Query 10*/
WITH Total AS (
SELECT customer.CustId, customer.Title, customer.FirstName, customer.LastName, product.product, SUM(betting.Bet_Amt) AS 'Total Amount'
FROM customer
JOIN account
	ON account.CustId = customer.CustId
JOIN betting
	ON betting.AccountNo = account.AccountNo
JOIN product
	ON product.CLASSID = betting.ClassId AND product.CATEGORYID = betting.CategoryId
GROUP BY customer.CustId, customer.Title, customer.FirstName, customer.LastName,  product.product
ORDER BY customer.FirstName ASC, SUM(betting.Bet_Amt) DESC
),
ranked AS (
 SELECT *, ROW_NUMBER() OVER (PARTITION BY CustId
      ORDER BY 'Total Amount' DESC
    ) AS rn
  FROM Total
)
SELECT Title, FirstName, LastName, product
FROM ranked
WHERE rn = 1
ORDER BY FirstName;
