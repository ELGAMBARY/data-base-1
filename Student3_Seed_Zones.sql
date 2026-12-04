/*
    Team 147 - Student 3
    Seed the delivery zones required by the Partner/Rider workflows.

    Safe to run more than once: existing zone names are not inserted again.
    Run this after Team_147.sql has created dbo.Zone.
*/

SET NOCOUNT ON;

INSERT INTO dbo.Zone (zone_name, delivery_fee)
SELECT seed.zone_name, seed.delivery_fee
FROM (VALUES
    ('Maadi',     CAST(20.00 AS DECIMAL(10,2))),
    ('Zamalek',   CAST(25.00 AS DECIMAL(10,2))),
    ('Nasr City', CAST(15.00 AS DECIMAL(10,2))),
    ('New Cairo', CAST(30.00 AS DECIMAL(10,2)))
) AS seed(zone_name, delivery_fee)
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Zone AS existing
    WHERE existing.zone_name = seed.zone_name
);

-- Show the four zones and their fees after seeding.
SELECT zone_id, zone_name, delivery_fee
FROM dbo.Zone
WHERE zone_name IN ('Maadi', 'Zamalek', 'Nasr City', 'New Cairo')
ORDER BY zone_name;
