import CoreGraphics

/// Finds how wide a wrapped paragraph should be so its lines come out about
/// the same length, instead of full lines with a word or two left alone on
/// the last one. It is the narrowest width that still needs no more lines
/// than the widest one allowed.
public struct BalancedWrapping {
    /// How close to the narrowest width the search gets, in points: closer
    /// than a point makes no difference anyone can see.
    public static let precision: CGFloat = 1

    private let precision: CGFloat

    public init(precision: CGFloat = Self.precision) {
        self.precision = precision
    }

    /// - Parameters:
    ///   - widest: the most room the paragraph has.
    ///   - height: how tall the paragraph is when wrapped to a width. It
    ///     never grows as the width grows.
    public func width(within widest: CGFloat, height: (CGFloat) -> CGFloat) -> CGFloat {
        guard widest > precision else { return widest }
        let lines = height(widest)
        var tooNarrow: CGFloat = 0
        var wideEnough = widest
        while wideEnough - tooNarrow > precision {
            let middle = (tooNarrow + wideEnough) / 2
            if height(middle) > lines {
                tooNarrow = middle
            } else {
                wideEnough = middle
            }
        }
        return wideEnough
    }
}
