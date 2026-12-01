import Foundation

/// The end of what has been said, as the phrases it was said in: the ones
/// that are settled, then the one still being worked out. Only the end is
/// kept, since captions only ever show their last few lines.
public struct TranscriptTail: Equatable, Sendable {
    /// Far more than the most captions can show at once.
    public static let keptCharacters = 400

    private var settled: [HeardPhrase] = []
    private var pending: HeardPhrase?

    public init() {}

    /// Takes a result heard at a time: one that is final settles its
    /// phrase, and one that is not stands in for whatever is still being
    /// worked out. A phrase begins when its first result is heard.
    public mutating func take(_ text: String, isFinal: Bool, at time: Date) {
        let words = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let phrase = HeardPhrase(words: words, began: pending?.began ?? time, ended: time)
        guard isFinal else {
            pending = words.isEmpty ? nil : phrase
            return
        }
        pending = nil
        if !words.isEmpty { settled.append(phrase) }
        // The oldest phrases go once the newer ones alone are enough.
        while settled.count > 1, settled.dropFirst().map(\.words.count).reduce(0, +) >= Self.keptCharacters {
            settled.removeFirst()
        }
    }

    public var speech: HeardSpeech {
        HeardSpeech(phrases: settled + (pending.map { [$0] } ?? []))
    }
}

/// Words said together, from the first moment they were heard to the last.
public struct HeardPhrase: Equatable, Sendable {
    public var words: String
    public var began: Date
    public var ended: Date

    public init(words: String, began: Date, ended: Date) {
        self.words = words
        self.began = began
        self.ended = ended
    }
}

/// Putting phrases back together as one run of text.
enum TranscriptText {
    /// The phrases one after another, ending with the last characters
    /// that are kept, starting at a word so none is cut in half.
    static func joined(_ phrases: [HeardPhrase]) -> String {
        let text = phrases.map(\.words).filter { !$0.isEmpty }.joined(separator: " ")
        guard text.count > TranscriptTail.keptCharacters else { return text }
        let end = String(text.suffix(TranscriptTail.keptCharacters))
        guard let space = end.firstIndex(of: " ") else { return end }
        return String(end[end.index(after: space)...])
    }
}
