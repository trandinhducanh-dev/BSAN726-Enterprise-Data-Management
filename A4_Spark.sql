-- Spark SQL | Requires WildlifeStrikes and FortuneCompanies views.

-- Kansas incidents
SELECT INCIDENT_MONTH, AIRPORT_ID, HEIGHT
FROM WildlifeStrikes
WHERE STATE = 'KS';

-- Top airports
SELECT AIRPORT_ID, COUNT(*) AS reported_strikes
FROM WildlifeStrikes
WHERE AIRPORT_ID IS NOT NULL AND AIRPORT_ID <> 'ZZZZ'
GROUP BY AIRPORT_ID
ORDER BY reported_strikes DESC, AIRPORT_ID
LIMIT 5;

-- Text sort for comparison only
SELECT Company, RevenueMil FROM FortuneCompanies ORDER BY RevenueMil DESC;

-- Numeric sort
SELECT Company, CAST(RevenueMil AS BIGINT) AS revenue_mil
FROM FortuneCompanies
ORDER BY revenue_mil DESC;
