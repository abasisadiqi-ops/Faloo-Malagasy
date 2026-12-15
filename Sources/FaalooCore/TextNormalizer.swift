import Foundation

/// Normalises transcripts before they are compared: canonical composition (NFC), one apostrophe form, lower case,
/// punctuation removed except apostrophes and hyphens between two word characters, and single spaces between words.
///
/// With `marksAreWordCharacters` set to `false`, the output matches `norm` in the research scoring script exactly.
/// The default keeps combining marks inside words, so a letter without a precomposed form (for example n with a
/// diaeresis) stays one word.
public struct TextNormalizer: Hashable, Sendable {
    /// Characters replaced by `apostrophe` before anything else.
    public var apostropheVariants: Set<Unicode.Scalar>
    /// The single apostrophe form kept in the output.
    public var apostrophe: Unicode.Scalar
    /// Characters kept only between two word characters, as in "an'ny" or "cin-ko".
    public var wordJoiners: Set<Unicode.Scalar>
    /// Applies full lower-case mapping, including the final form of capital sigma.
    public var lowercases: Bool
    /// Treats combining marks (categories Mn, Mc and Me) as word characters.
    public var marksAreWordCharacters: Bool

    public init(
        apostropheVariants: Set<Unicode.Scalar> = ["\u{2019}", "\u{2018}", "\u{02BC}", "`", "\u{00B4}"],
        apostrophe: Unicode.Scalar = "'",
        wordJoiners: Set<Unicode.Scalar> = ["'", "-"],
        lowercases: Bool = true,
        marksAreWordCharacters: Bool = true
    ) {
        self.apostropheVariants = apostropheVariants
        self.apostrophe = apostrophe
        self.wordJoiners = wordJoiners
        self.lowercases = lowercases
        self.marksAreWordCharacters = marksAreWordCharacters
    }

    /// The settings of the research scoring script, for results that must agree with it.
    public static let researchScript = TextNormalizer(marksAreWordCharacters: false)

    public func normalize(_ text: String) -> String {
        var scalars = Array(text.precomposedStringWithCanonicalMapping.unicodeScalars)
        for index in scalars.indices where apostropheVariants.contains(scalars[index]) {
            scalars[index] = apostrophe
        }
        if lowercases {
            scalars = Self.lowercased(scalars)
        }
        let space: Unicode.Scalar = " "
        let kept = scalars.map { scalar -> Unicode.Scalar in
            isWordCharacter(scalar) || Self.isWhitespace(scalar) || wordJoiners.contains(scalar) ? scalar : space
        }
        var result = kept
        for index in kept.indices where wordJoiners.contains(kept[index]) && !isWordCharacter(kept[index]) {
            let joinsBefore = index > 0 && isWordCharacter(kept[index - 1])
            let joinsAfter = index + 1 < kept.count && isWordCharacter(kept[index + 1])
            if !(joinsBefore && joinsAfter) {
                result[index] = space
            }
        }
        var words: [String] = []
        var word = String.UnicodeScalarView()
        for scalar in result {
            if Self.isWhitespace(scalar) {
                if !word.isEmpty {
                    words.append(String(word))
                    word = String.UnicodeScalarView()
                }
            } else {
                word.append(scalar)
            }
        }
        if !word.isEmpty {
            words.append(String(word))
        }
        return words.joined(separator: " ")
    }

    /// Letters, numbers and the underscore (Python's `\w`), plus combining marks when `marksAreWordCharacters` is set.
    public func isWordCharacter(_ scalar: Unicode.Scalar) -> Bool {
        if scalar == "_" {
            return true
        }
        let properties = scalar.properties
        switch properties.generalCategory {
        case .uppercaseLetter, .lowercaseLetter, .titlecaseLetter, .modifierLetter, .otherLetter:
            return true
        case .nonspacingMark, .spacingMark, .enclosingMark:
            return marksAreWordCharacters
        default:
            return properties.numericType != nil
        }
    }

    /// Unicode white space, plus the four information separators that Python's `str.isspace` also counts.
    public static func isWhitespace(_ scalar: Unicode.Scalar) -> Bool {
        scalar.properties.isWhitespace || (0x1C...0x1F).contains(scalar.value)
    }

    /// Full lower-case mapping, with capital sigma becoming final sigma at the end of a word, as Python's `str.lower`.
    static func lowercased(_ scalars: [Unicode.Scalar]) -> [Unicode.Scalar] {
        var result: [Unicode.Scalar] = []
        result.reserveCapacity(scalars.count)
        for (index, scalar) in scalars.enumerated() {
            if scalar == "\u{03A3}" {
                result.append(isFinalSigma(scalars, at: index) ? "\u{03C2}" : "\u{03C3}")
            } else {
                result.append(contentsOf: scalar.properties.lowercaseMapping.unicodeScalars)
            }
        }
        return result
    }

    private static func isFinalSigma(_ scalars: [Unicode.Scalar], at index: Int) -> Bool {
        var before = index - 1
        while before >= 0 && scalars[before].properties.isCaseIgnorable {
            before -= 1
        }
        guard before >= 0 && scalars[before].properties.isCased else {
            return false
        }
        var after = index + 1
        while after < scalars.count && scalars[after].properties.isCaseIgnorable {
            after += 1
        }
        return after == scalars.count || !scalars[after].properties.isCased
    }
}
