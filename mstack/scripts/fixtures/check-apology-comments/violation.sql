-- The vendor table has no primary key; dedupe happens in the loader.
-- hacky fix for now
/* hacky but works */
SELECT DISTINCT id FROM vendor_rows;
