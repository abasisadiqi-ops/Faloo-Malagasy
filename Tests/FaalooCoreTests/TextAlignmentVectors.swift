// Test vectors. `shared` and `scores` are the shared CX-002 vectors; `python` was generated from the research scoring
// script's `norm` (2026-12-15). Non-ASCII characters are escaped so that the exact code points are visible.

import Testing

struct NormalizationVector: Sendable, CustomTestStringConvertible {
    let input: String
    let expected: String

    init(_ input: String, _ expected: String) {
        self.input = input
        self.expected = expected
    }

    var testDescription: String { input.debugDescription }
}

struct ScoreVector: Sendable, CustomTestStringConvertible {
    let reference: String
    let hypothesis: String
    let wer: Double
    let cer: Double

    init(_ reference: String, _ hypothesis: String, wer: Double, cer: Double) {
        self.reference = reference
        self.hypothesis = hypothesis
        self.wer = wer
        self.cer = cer
    }

    var testDescription: String { "\(reference.debugDescription) / \(hypothesis.debugDescription)" }
}

enum Vectors {
    static let shared: [NormalizationVector] = [
        NormalizationVector("Very ny CIN-ko, aiza no manao d\u{E9}claration de perte?", "very ny cin-ko aiza no manao d\u{E9}claration de perte"),
        NormalizationVector("ho an\u{2019}ny zanako.", "ho an'ny zanako"),
        NormalizationVector("'Tsara' - hoy izy", "tsara hoy izy"),
        NormalizationVector("Manao ahoana  ianao?!", "manao ahoana ianao"),
        NormalizationVector("Tsy mety ny carte d'identite\u{301}-ko", "tsy mety ny carte d'identit\u{E9}-ko"),
        NormalizationVector("Mbola tsy vita\u{2026} \u{AB}Eny\u{BB} hoy i Rakoto", "mbola tsy vita eny hoy i rakoto"),
        NormalizationVector("Fa\u{2BB}aloo", "fa\u{2BB}aloo"),
        NormalizationVector("\u{D4} ry Zanahary!", "\u{F4} ry zanahary"),
        NormalizationVector("Andro 12 \u{2014} telo ambin'ny folo", "andro 12 telo ambin'ny folo"),
        NormalizationVector("  ny  ", "ny"),
    ]

    static let python: [NormalizationVector] = [
        NormalizationVector("a--b c-'d e'-f", "a b c d e f"),
        NormalizationVector("--ny-- 'ny' ny'", "ny ny ny"),
        NormalizationVector("rock\u{2019}n\u{2019}roll \u{2018}ok\u{2019}.", "rock'n'roll ok"),
        NormalizationVector("\u{39F}\u{394}\u{39F}\u{3A3} \u{3A3}\u{391}\u{3A3} \u{3A3} \u{391}\u{3A3}.", "\u{3BF}\u{3B4}\u{3BF}\u{3C2} \u{3C3}\u{3B1}\u{3C2} \u{3C3} \u{3B1}\u{3C2}"),
        NormalizationVector("\u{130}zmir", "i zmir"),
        NormalizationVector("snake_case x_ _y", "snake_case x_ _y"),
        NormalizationVector("\u{BD} \u{B2} 3rd \u{663}", "\u{BD} \u{B2} 3rd \u{663}"),
        NormalizationVector("a\u{1C}b\u{A0}c\u{3000}d\u{9}z", "a b c d z"),
        NormalizationVector("e\u{301} E\u{301}", "\u{E9} \u{E9}"),
        NormalizationVector("Stra\u{DF}e", "stra\u{DF}e"),
        NormalizationVector("\u{1C5}emal", "\u{1C6}emal"),
        NormalizationVector("Mpanjaka \u{FB01}", "mpanjaka \u{FB01}"),
        NormalizationVector("n\u{308}y", "n y"),
        NormalizationVector("tsy- -tsy e-mail", "tsy tsy e-mail"),
        NormalizationVector("\u{1F44D} tsara", "tsara"),
        NormalizationVector("A.B,C;D:E!F?G", "a b c d e f g"),
        NormalizationVector("Fa\u{2BB}aloo `tsara\u{B4} \u{2BC}ny", "fa\u{2BB}aloo tsara ny"),
        NormalizationVector("\u{627}\u{644}\u{644}\u{63A}\u{629} \u{627}\u{644}\u{639}\u{631}\u{628}\u{64A}\u{629}\u{61F}", "\u{627}\u{644}\u{644}\u{63A}\u{629} \u{627}\u{644}\u{639}\u{631}\u{628}\u{64A}\u{629}"),
        NormalizationVector("", ""),
    ]

    static let scores: [ScoreVector] = [
        ScoreVector("very ny cin-ko aiza no manao", "veriny s iennako aiza ny manao", wer: 0.6667, cer: 0.2857),
        ScoreVector("manao ahoana ianao", "manao ahoana ianao", wer: 0.0, cer: 0.0),
        ScoreVector("tsara be", "", wer: 1.0, cer: 1.0),
        ScoreVector("", "tsara", wer: 1.0, cer: 5.0),
        ScoreVector("ho an'ny zanako", "ho an ny zanako", wer: 0.6667, cer: 0.0667),
    ]
}
