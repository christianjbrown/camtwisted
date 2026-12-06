import CamTwistControl
import SwiftUI

/// Wraps text into lines of about the same length, so a paragraph never
/// ends on a word or two left alone. It takes only as much width as the
/// balanced lines need, and the stack it sits in places it.
struct BalancedLines: SwiftUI.Layout {
    private let wrapping = BalancedWrapping()

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let text = subviews.first else { return .zero }
        guard let room = proposal.width, room.isFinite else { return text.sizeThatFits(proposal) }
        return text.sizeThatFits(ProposedViewSize(width: balancedWidth(of: text, within: room), height: nil))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let text = subviews.first else { return }
        let width = balancedWidth(of: text, within: bounds.width)
        text.place(
            at: CGPoint(x: bounds.midX, y: bounds.minY), anchor: .top,
            proposal: ProposedViewSize(width: width, height: nil)
        )
    }

    private func balancedWidth(of text: LayoutSubview, within room: CGFloat) -> CGFloat {
        wrapping.width(within: room) { text.sizeThatFits(ProposedViewSize(width: $0, height: nil)).height }
    }
}

extension View {
    /// Wraps this text into lines of about the same length.
    func balancedLines() -> some View {
        BalancedLines { self }
    }
}
