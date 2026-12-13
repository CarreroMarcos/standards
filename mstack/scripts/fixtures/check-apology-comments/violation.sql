-- The vendor table has no primary key; dedupe happens in the loader.
-- hacky fix for now
SELECT DISTINCT id FROM vendor_rows;
