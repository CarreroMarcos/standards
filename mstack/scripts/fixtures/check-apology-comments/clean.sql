-- The vendor table has no primary key; dedupe happens in the loader.
-- shortcut: DISTINCT covers the known duplicates for now; upgrade to a
-- keyed merge if the vendor adds a second feed
-- Pins the documented limitation: quoted spans inside comments are
-- stripped too, so the quoted trigger word on the next line slips through.
-- the API rejects it with 'sorry, quota exceeded'
SELECT DISTINCT id FROM vendor_rows;
