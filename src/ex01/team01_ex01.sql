insert into currency values (100, 'EUR', 0.85, '2022-01-01 13:29');
insert into currency values (100, 'EUR', 0.79, '2022-01-08 13:29');

SELECT COALESCE("user".name, 'not defined'), 
	COALESCE("user".lastname, 'not defined'), 
	COALESCE(cur.name, cur2.name) AS currency_name,
	CAST(COALESCE(cur.rate_to_usd, cur2.rate_to_usd) * balance.money AS FLOAT) AS currency_in_usd
FROM balance
FULL JOIN "user" ON "user".id = user_id
LEFT JOIN LATERAL
	(
		SELECT *
		FROM currency AS c
		WHERE id = currency_id
			AND c.updated < balance.updated
		ORDER BY updated DESC
		LIMIT 1
	) as cur ON cur.id = currency_id
LEFT JOIN LATERAL
	(
		SELECT *
		FROM currency AS c
		WHERE id = currency_id
			AND c.updated > balance.updated
		ORDER BY updated
		LIMIT 1
	) as cur2 ON cur2.id = currency_id
where balance.currency_id in (select distinct id from currency)
ORDER BY 1 DESC, 2, 3;
