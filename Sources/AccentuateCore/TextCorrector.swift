/// Corrects a block of text in one go, for text the user selected and asked to fix.
///
/// It runs the same engine as live typing, but since the user asked explicitly it does not
/// wait for "enough context": the language is decided once, on the whole text.
public struct TextCorrector {
    private let suggester: AccentSuggesting
    private let detector: LanguageDetecting

    public init(suggester: AccentSuggesting, detector: LanguageDetecting) {
        self.suggester = suggester
        self.detector = detector
    }

    public func corrected(_ text: String, selection: LanguageSelection) -> String {
        let language: Language
        switch selection {
        case .fixed(let chosen):
            language = chosen
        case .auto:
            // Whatever the recognizer leans to, as long as it is a language we correct (not English).
            guard let detected = detector.detect(text, minimumConfidence: 0) else { return text }
            language = detected
        }

        var engine = CorrectionEngine(suggester: suggester, detector: detector, minimumContextWords: 0)
        engine.selection = .fixed(language)
        engine.confidence = 0 // already decided

        // A final line break makes the engine judge the last sentence; it is dropped afterwards.
        var output = ""
        for character in text + "\n" {
            if case .replace(let original, let replacement)? = engine.process(.character(character)) {
                output.removeLast(original.count)
                output += replacement
            }
            output.append(character)
        }
        output.removeLast()
        return output
    }
}
