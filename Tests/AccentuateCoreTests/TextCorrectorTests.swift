import Testing
@testable import AccentuateCore

private struct TableSuggester: AccentSuggesting {
    let table = ["ecole": "école", "deja": "déjà", "ete": "été"]
    func replacement(for word: String, before: String, after: String, language: Language) -> String? {
        table[word.lowercased()].map { word.first?.isUppercase == true ? $0.prefix(1).uppercased() + $0.dropFirst() : $0 }
    }
}

private struct Detector: LanguageDetecting {
    var language: Language?
    var minimums: [Double] = []
    func detect(_ text: String, minimumConfidence: Double) -> Language? { language }
    func confidence(of candidate: Language, in text: String) -> Double { language == candidate ? 1 : 0 }
}

struct TextCorrectorTests {
    let corrector = TextCorrector(suggester: TableSuggester(), detector: Detector(language: .french))

    @Test func correctsEveryWordOfTheSelection() {
        #expect(corrector.corrected("ecole deja", selection: .auto) == "école déjà")
    }

    @Test func keepsLayoutAndPunctuation() {
        #expect(corrector.corrected("Ecole.\n\n  deja, ete !", selection: .auto) == "École.\n\n  déjà, été !")
    }

    @Test func doesNotWaitForContextOnAShortSelection() {
        #expect(corrector.corrected("ecole", selection: .auto) == "école")
    }

    @Test func leavesTextInAnotherLanguageAlone() {
        let english = TextCorrector(suggester: TableSuggester(), detector: Detector(language: nil))
        #expect(english.corrected("ecole deja", selection: .auto) == "ecole deja")
    }

    @Test func aChosenLanguageIsTakenAtItsWord() {
        // You picked the text and asked: no second-guessing about the language.
        let unsure = TextCorrector(suggester: TableSuggester(), detector: Detector(language: nil))
        #expect(unsure.corrected("ecole deja", selection: .fixed(.french)) == "école déjà")
    }

    @Test func emptySelectionStaysEmpty() {
        #expect(corrector.corrected("", selection: .auto) == "")
    }
}
