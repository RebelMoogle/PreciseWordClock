.pragma library

// Preserve lowercase connectors so Qt renders them as smaller capitals.
function wordInitials(text) {
    const connectors = ["before", "after", "of", "to", "past", "til"];
    return text.toLowerCase().replace(/[a-z]+/g, function(word, offset, source) {
        const isClockPrefix = word === "o"
            && (source[offset + 1] === "'" || source[offset + 1] === "’");
        return connectors.indexOf(word) !== -1 || isClockPrefix
            ? word : word.charAt(0).toUpperCase() + word.slice(1);
    });
}
