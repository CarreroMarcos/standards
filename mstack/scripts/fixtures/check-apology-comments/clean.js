// The vendor returns 200 with an error body; status alone cannot be trusted.
// shortcut: inlines the one live path for now; upgrade if a second caller appears
const value = parse(raw);
const message = `// sorry, that input was not understood`;
