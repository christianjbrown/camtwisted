import XCTest

/// Nobody is shown an error's own text, so nothing in the app may ask for it.
/// `FailureWording` is the one way from an error to the screen.
final class NoRawErrorTextTests: XCTestCase {
    private static let forbidden = ["localizedDescription", "localizedFailureReason", "\"\\(error"]
    private static let folders = ["App", "Sources"]
    private static let sourceType = "swift"
    /// Steps up from this file to the top of the repository.
    private static let depth = 3

    func testNoSourceAsksForAnErrorsOwnText() throws {
        var root = URL(fileURLWithPath: #filePath)
        for _ in 0..<Self.depth { root.deleteLastPathComponent() }
        var read = 0
        for folder in Self.folders {
            let files = try XCTUnwrap(FileManager.default.enumerator(
                at: root.appendingPathComponent(folder), includingPropertiesForKeys: nil
            ))
            for case let file as URL in files where file.pathExtension == Self.sourceType {
                let source = try String(contentsOf: file, encoding: .utf8)
                read += 1
                for text in Self.forbidden {
                    XCTAssertFalse(source.contains(text), "\(file.lastPathComponent) uses \(text)")
                }
            }
        }
        XCTAssertGreaterThan(read, 0)
    }
}
