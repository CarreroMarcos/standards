# The vendor returns 200 with an error body; status alone cannot be trusted.
value = parse(raw)
# shortcut: inlines the one live path for now; upgrade to a strategy
# dispatch if a second caller appears
other = parse(more)
# SHORTCUT: caps marker for now; upgrade when a second caller appears
message = "sorry, that input was not understood"
