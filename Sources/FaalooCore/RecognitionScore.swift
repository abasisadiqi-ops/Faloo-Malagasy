/// Edit counts behind word and character error rates. Counts from several utterances add up to corpus-level rates.
public struct RecognitionScore: Hashable, Sendable, Codable {
    public var wordEdits: Int
    public var referenceWords: Int
    public var characterEdits: Int
    /// Unicode scalars of the normalised reference, spaces included.
    public var referenceCharacters: Int

    public init(wordEdits: Int = 0, referenceWords: Int = 0, characterEdits: Int = 0, referenceCharacters: Int = 0) {
        self.wordEdits = wordEdits
        self.referenceWords = referenceWords
        self.characterEdits = characterEdits
        self.referenceCharacters = referenceCharacters
    }

    /// Word edits divided by the number of reference words, or by 1 when the reference is empty.
    public var wordErrorRate: Double {
        Double(wordEdits) / Double(max(referenceWords, 1))
    }

    /// Character edits divided by the number of reference characters, or by 1 when the reference is empty.
    public var characterErrorRate: Double {
        Double(characterEdits) / Double(max(referenceCharacters, 1))
    }

    public static func + (lhs: RecognitionScore, rhs: RecognitionScore) -> RecognitionScore {
        RecognitionScore(
            wordEdits: lhs.wordEdits + rhs.wordEdits,
            referenceWords: lhs.referenceWords + rhs.referenceWords,
            characterEdits: lhs.characterEdits + rhs.characterEdits,
            referenceCharacters: lhs.referenceCharacters + rhs.referenceCharacters)
    }

    /// A rate rounded to `places` decimal places, half to even, for reports that print four places.
    /// Exact ties can differ from Python's `round` in the last place; compare the counts when that matters.
    public static func rounded(_ rate: Double, places: Int = 4) -> Double {
        var scale = 1.0
        for _ in 0..<max(places, 0) {
            scale *= 10
        }
        return (rate * scale).rounded(.toNearestOrEven) / scale
    }
}

/// A normalised reference and hypothesis, their word alignment and their edit counts.
public struct WordAlignment: Hashable, Sendable {
    public let reference: String
    public let hypothesis: String
    public let words: [AlignedPair<String>]
    public let score: RecognitionScore
}

/// Normalises, aligns and scores transcripts. Words and characters are compared by Unicode scalars,
/// without canonical equivalence, so results agree with the research scoring script.
public struct RecognitionScorer: Hashable, Sendable {
    public var normalizer: TextNormalizer

    public init(normalizer: TextNormalizer = TextNormalizer()) {
        self.normalizer = normalizer
    }

    public func align(reference: String, hypothesis: String) -> WordAlignment {
        let normalisedReference = normalizer.normalize(reference)
        let normalisedHypothesis = normalizer.normalize(hypothesis)
        let referenceWords = Self.words(normalisedReference)
        let hypothesisWords = Self.words(normalisedHypothesis)
        let words = EditAlignment.align(referenceWords, hypothesisWords, by: Self.sameScalars)
        let referenceScalars = Array(normalisedReference.unicodeScalars)
        let score = RecognitionScore(
            wordEdits: words.filter { $0.operation != .match }.count,
            referenceWords: referenceWords.count,
            characterEdits: EditAlignment.distance(referenceScalars, Array(normalisedHypothesis.unicodeScalars)),
            referenceCharacters: referenceScalars.count)
        return WordAlignment(
            reference: normalisedReference, hypothesis: normalisedHypothesis, words: words, score: score)
    }

    public func score(reference: String, hypothesis: String) -> RecognitionScore {
        align(reference: reference, hypothesis: hypothesis).score
    }

    /// Corpus-level counts: the sum over all pairs.
    public func score(_ pairs: [(reference: String, hypothesis: String)]) -> RecognitionScore {
        pairs.reduce(RecognitionScore()) { total, pair in
            total + score(reference: pair.reference, hypothesis: pair.hypothesis)
        }
    }

    /// Splits on the space scalar. Splitting characters would not split before a word that begins with a combining mark.
    static func words(_ normalised: String) -> [String] {
        normalised.unicodeScalars.split(separator: " ").map { String($0) }
    }

    static func sameScalars(_ lhs: String, _ rhs: String) -> Bool {
        lhs.unicodeScalars.elementsEqual(rhs.unicodeScalars)
    }
}
