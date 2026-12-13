# The vendor returns 200 with an error body; status alone cannot be trusted.
value = parse(raw)
# shortcut: inlines the one live path for now; upgrade to a strategy
# dispatch if a second caller appears
other = parse(more)
message = "sorry, that input was not understood"
