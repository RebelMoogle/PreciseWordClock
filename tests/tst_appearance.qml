import QtQuick
import QtTest
import "../package/contents/ui/Appearance.js" as Appearance

TestCase {
    name: "Appearance"

    function test_wordInitials_data() {
        return [
            { tag: "connecting words", input: "thirteen to nine", expected: "Thirteen to Nine" },
            { tag: "half past", input: "Half past eight", expected: "Half past Eight" },
            { tag: "hyphen", input: "twenty-one after eight", expected: "Twenty-One after Eight" },
            { tag: "apostrophe", input: "eight o'clock", expected: "Eight o'Clock" },
            { tag: "curly apostrophe", input: "eight o’clock", expected: "Eight o’Clock" },
            { tag: "other connectors", input: "one before two of three", expected: "One before Two of Three" }
        ];
    }

    function test_wordInitials(data) {
        compare(Appearance.wordInitials(data.input), data.expected);
    }
}
