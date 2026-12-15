import Testing
@testable import FaalooCore

/// Unicode scalar values, so that canonically equivalent strings with different code points do not compare equal.
private func scalars(_ text: String) -> [UInt32] {
    text.unicodeScalars.map(\.value)
}

@Suite struct TextNormalizerTests {

    @Test(arguments: Vectors.shared)
    func sharedVectors(_ vector: NormalizationVector) {
        #expect(scalars(TextNormalizer().normalize(vector.input)) == scalars(vector.expected))
        #expect(scalars(TextNormalizer.researchScript.normalize(vector.input)) == scalars(vector.expected))
    }

    @Test(arguments: Vectors.python)
    func researchScriptParity(_ vector: NormalizationVector) {
        #expect(scalars(TextNormalizer.researchScript.normalize(vector.input)) == scalars(vector.expected))
    }

    @Test(arguments: Vectors.shared + Vectors.python)
    func idempotent(_ vector: NormalizationVector) {
        for normalizer in [TextNormalizer(), TextNormalizer.researchScript] {
            let once = normalizer.normalize(vector.input)
            #expect(scalars(normalizer.normalize(once)) == scalars(once))
        }
    }

    @Test func combiningMarksStayInWords() {
        let normalizer = TextNormalizer()
        #expect(scalars(normalizer.normalize("N\u{308}y")) == scalars("n\u{308}y"))
        #expect(scalars(normalizer.normalize("\u{130}zmir")) == scalars("i\u{307}zmir"))
        #expect(scalars(TextNormalizer.researchScript.normalize("n\u{308}y")) == scalars("n y"))
    }

    @Test func settings() {
        #expect(TextNormalizer(lowercases: false).normalize("Very ny CIN-ko!") == "Very ny CIN-ko")
        #expect(TextNormalizer(wordJoiners: []).normalize("cin-ko an'ny") == "cin ko an ny")
        #expect(TextNormalizer(apostropheVariants: []).normalize("an\u{2019}ny an'ny") == "an ny an'ny")
        let curly = TextNormalizer(apostrophe: "\u{2019}", wordJoiners: ["\u{2019}", "-"])
        #expect(scalars(curly.normalize("an\u{2018}ny an'ny")) == scalars("an\u{2019}ny an ny"))
    }
}

@Suite struct EditAlignmentTests {

    @Test func alignment() {
        let pairs = EditAlignment.align(["a", "b", "c"], ["a", "x", "c", "d"])
        #expect(pairs.map(\.operation) == [.match, .substitution, .match, .insertion])
        #expect(pairs[1] == AlignedPair(operation: .substitution, reference: "b", hypothesis: "x"))
        #expect(pairs[3] == AlignedPair(operation: .insertion, reference: nil, hypothesis: "d"))
    }

    @Test func emptySequences() {
        #expect(EditAlignment.align([String](), []).isEmpty)
        #expect(EditAlignment.align([], ["a", "b"]).map(\.operation) == [.insertion, .insertion])
        #expect(EditAlignment.align(["a", "b"], []).map(\.operation) == [.deletion, .deletion])
        #expect(EditAlignment.distance([Int](), [1, 2, 3]) == 3)
        #expect(EditAlignment.distance([1, 2, 3], [Int]()) == 3)
    }

    @Test(arguments: [
        ("kitten", "sitting", 3), ("flaw", "lawn", 2), ("", "", 0), ("abc", "abc", 0), ("ab", "ba", 2), ("tsara", "", 5),
    ])
    func distanceAgreesWithAlignment(_ reference: String, _ hypothesis: String, _ expected: Int) {
        let left = Array(reference.unicodeScalars)
        let right = Array(hypothesis.unicodeScalars)
        #expect(EditAlignment.distance(left, right) == expected)
        let pairs = EditAlignment.align(left, right)
        #expect(pairs.filter { $0.operation != .match }.count == expected)
        #expect(pairs.compactMap(\.reference) == left)
        #expect(pairs.compactMap(\.hypothesis) == right)
    }
}

@Suite struct RecognitionScorerTests {

    @Test(arguments: Vectors.scores)
    func sharedScores(_ vector: ScoreVector) {
        for normalizer in [TextNormalizer(), TextNormalizer.researchScript] {
            let score = RecognitionScorer(normalizer: normalizer).score(
                reference: vector.reference, hypothesis: vector.hypothesis)
            #expect(RecognitionScore.rounded(score.wordErrorRate) == vector.wer)
            #expect(RecognitionScore.rounded(score.characterErrorRate) == vector.cer)
        }
    }

    @Test func corpusScore() {
        let pairs = Vectors.scores.map { (reference: $0.reference, hypothesis: $0.hypothesis) }
        let score = RecognitionScorer().score(pairs)
        // The research scoring script gives 0.6429 and 0.3188 over 14 words and 69 characters for these pairs.
        #expect(score.referenceWords == 14)
        #expect(score.referenceCharacters == 69)
        #expect(RecognitionScore.rounded(score.wordErrorRate) == 0.6429)
        #expect(RecognitionScore.rounded(score.characterErrorRate) == 0.3188)
    }

    @Test func wordOperations() {
        let alignment = RecognitionScorer().align(reference: "Ho an\u{2019}ny zanako.", hypothesis: "ho an ny zanako")
        #expect(alignment.reference == "ho an'ny zanako")
        #expect(alignment.words == [
            AlignedPair(operation: .match, reference: "ho", hypothesis: "ho"),
            AlignedPair(operation: .insertion, reference: nil, hypothesis: "an"),
            AlignedPair(operation: .substitution, reference: "an'ny", hypothesis: "ny"),
            AlignedPair(operation: .match, reference: "zanako", hypothesis: "zanako"),
        ])
        #expect(alignment.score == RecognitionScore(
            wordEdits: 2, referenceWords: 3, characterEdits: 1, referenceCharacters: 15))
    }

    @Test func wordsAreComparedByScalars() {
        // "e" + U+0301 and U+00E9 are canonically equivalent, so Swift's == treats them as equal; the scorer does not.
        #expect(!RecognitionScorer.sameScalars("e\u{301}", "\u{E9}"))
        #expect(RecognitionScorer.words("a \u{301}b") == ["a", "\u{301}b"])
    }

    @Test func rounding() {
        #expect(RecognitionScore.rounded(2.0 / 3.0) == 0.6667)
        #expect(RecognitionScore.rounded(1.0 / 15.0) == 0.0667)
        #expect(RecognitionScore.rounded(0.123456, places: 2) == 0.12)
        #expect(RecognitionScore(wordEdits: 1).wordErrorRate == 1.0)
    }
}
