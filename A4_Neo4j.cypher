// Neo4j | Use a fresh graph. Repeating the import creates duplicate relationships.

// Network import and counts
LOAD CSV WITH HEADERS FROM
'https://raw.githubusercontent.com/KarAnalytics/InternationalTrade2017/main/country_names_with_info_and_latlong.csv' AS row
WITH row WHERE row.Id IS NOT NULL
MERGE (c:Country {ID: row.Id})
SET c.Country = row.Country, c.Continent = row.Continent,
c.Population = toInteger(row.Population);

LOAD CSV WITH HEADERS FROM
'https://raw.githubusercontent.com/KarAnalytics/InternationalTrade2017/main/edges_trade_2017_simple.csv' AS row
MATCH (s:Country {ID: row.Source}), (t:Country {ID: row.Target})
CREATE (s)-[:TRADE {YearOfTrade: toInteger(row.Year),
TotalExportValue: toFloat(row.export_val),
TotalImportValue: toFloat(row.import_val)}]->(t);

MATCH (c:Country)
RETURN count(c) AS countries;

MATCH ()-[r:TRADE]->()
RETURN count(r) AS trade_relationships;

// Vietnam destinations
MATCH (:Country {Country: 'Vietnam'})-[r:TRADE]->(buyer:Country)
RETURN buyer.Country AS destination,
round(sum(r.TotalExportValue) / 1e9, 2) AS exports_bn
ORDER BY exports_bn DESC, destination
LIMIT 5;

// African suppliers
MATCH (s:Country)-[:TRADE]->(:Country {Country: 'Brazil'})
WHERE s.Continent = 'Africa'
RETURN count(DISTINCT s) AS african_suppliers;

// Asian exporters
MATCH (s:Country)-[r:TRADE]->(b:Country)
WHERE s.Continent = 'Asia' AND b.Continent = 'South America'
RETURN s.Country AS exporter,
round(sum(r.TotalExportValue) / 1e9, 2) AS exports_bn
ORDER BY exports_bn DESC, exporter
LIMIT 5;

// Two-way trade
MATCH (v:Country {Country: 'Vietnam'})-[:TRADE]->(p:Country)
-[:TRADE]->(v)
WHERE p.Continent = 'South America'
RETURN count(DISTINCT p) AS partners;

// Shared buyers
MATCH (:Country {Country: 'Brazil'})-[:TRADE]->(b:Country)
<-[:TRADE]-(:Country {Country: 'Argentina'})
WHERE b.Continent = 'South America'
RETURN DISTINCT b.Country AS importer
ORDER BY importer;

// Original error from the debugging exercise. Missing properties.
// MATCH (c1:Country)-[r:TRADE]->(c2:Country)
// WHERE c1.name = 'United States'
// RETURN count(DISTINCT c2.name) AS importers;

// Property check
MATCH (c:Country {Country: 'United States'})
RETURN keys(c) AS property_keys, c.Country AS country,
c.name AS attempted_property;

// Distinct buyers
MATCH (:Country {Country: 'United States'})-[:TRADE]->(b:Country)
RETURN count(DISTINCT b) AS importers;

// Export value
MATCH (:Country {Country: 'United States'})-[r:TRADE]->(:Country)
RETURN round(sum(r.TotalExportValue) / 1e9, 2) AS exports_bn;
