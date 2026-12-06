import CoreGraphics
import XCTest
@testable import CamTwistControl

final class BalancedWrappingTests: XCTestCase {
    /// A paragraph 250 points long on one line, in lines 20 points tall.
    private func paragraph(_ width: CGFloat) -> CGFloat {
        (250 / width).rounded(.up) * 20
    }

    func testTheLinesShareTheWidthTheyNeed() {
        // Two lines at 200 points wide: 200 and 50. Balanced, 125 and 125.
        let width = BalancedWrapping().width(within: 200, height: paragraph)
        XCTAssertEqual(width, 125, accuracy: BalancedWrapping.precision)
        XCTAssertEqual(paragraph(width), paragraph(200), "no more lines than before")
    }

    func testOneLineShrinksToTheText() {
        XCTAssertEqual(BalancedWrapping().width(within: 400, height: paragraph), 250, accuracy: BalancedWrapping.precision)
    }

    func testNoRoomIsLeftAsItIs() {
        XCTAssertEqual(BalancedWrapping().width(within: 0, height: paragraph), 0)
        XCTAssertEqual(BalancedWrapping(precision: 10).width(within: 8, height: paragraph), 8)
    }
}
