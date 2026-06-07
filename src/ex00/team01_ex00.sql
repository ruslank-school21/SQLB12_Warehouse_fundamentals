WITH last_currency AS (
	SELECT DISTINCT ON (id)
		id,
		name,
		rate_to_usd,
		updated
	FROM currency
	ORDER BY id, updated DESC
),
	balance_grouped AS (
		SELECT
			user_id,
			type,
			currency_id,
			SUM(money) AS volume
		FROM balance
		GROUP BY user_id, type, currency_id
)

SELECT 
	COALESCE (u.name, 'not defined') AS name,
	COALESCE (u.lastname, 'not defined') AS lastname,
	bg.type,
	bg.volume AS volume,
	COALESCE (lc.name, 'not defined') AS currency_name,
	COALESCE (lc.rate_to_usd, 1) AS last_rate_to_usd,
	bg.volume * COALESCE (lc.rate_to_usd, 1) AS total_volume_in_usd
FROM balance_grouped AS bg
	FULL JOIN "user" AS u
		ON u.id = bg.user_id
	LEFT JOIN last_currency AS lc
		ON lc.id = bg.currency_id
ORDER BY
	name DESC,
	lastname ASC,
	bg.type ASC;