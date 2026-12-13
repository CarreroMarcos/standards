-- The vendor table has no primary key; dedupe happens in the loader.
-- shortcut: DISTINCT covers the known duplicates for now; upgrade to a
-- keyed merge if the vendor adds a second feed
SELECT DISTINCT id FROM vendor_rows;
