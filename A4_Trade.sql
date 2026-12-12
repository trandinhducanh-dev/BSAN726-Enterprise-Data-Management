-- Relational equivalent of the trade graph query. Requires COUNTRY and TRADE tables.

-- Shared South American buyers
SELECT DISTINCT b.Country AS importer
FROM COUNTRY b
JOIN TRADE tb ON tb.Target = b.ID
JOIN COUNTRY br ON br.ID = tb.Source
JOIN TRADE ta ON ta.Target = b.ID
JOIN COUNTRY ar ON ar.ID = ta.Source
WHERE b.Continent = 'South America'
  	AND br.Country = 'Brazil'
  	AND ar.Country = 'Argentina'
ORDER BY importer;
