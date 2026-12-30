import CamTwistCore
import XCTest

private struct RawFailure: Error {
    let detail = "POSIX 61 at /private/var/thing"
}

private struct WrittenFailure: PlainLanguageError {
    var errorDescription: String? { "That file is too old." }
}

private final class KeptFailures: FailureLogging, @unchecked Sendable {
    var all: [String] = []
    func log(_ failure: String) { all.append(failure) }
}

final class FailureWordingTests: XCTestCase {
    private let kept = KeptFailures()
    private lazy var wording = FailureWording(failures: kept)

    func testAnUnknownErrorIsToldInTheGivenSentenceAndLogged() {
        XCTAssertEqual(wording.sentence(for: RawFailure(), otherwise: "It did not work."), "It did not work.")
        XCTAssertEqual(kept.all.count, 1)
        XCTAssertTrue(kept.all[0].contains("POSIX 61 at /private/var/thing"))
    }

    func testASentenceWrittenForAPersonIsShown() {
        XCTAssertEqual(wording.sentence(for: WrittenFailure(), otherwise: "No"), "That file is too old.")
        XCTAssertEqual(kept.all.count, 1)
    }

    func testAMicrophoneScriptThatWillNotStartIsToldPlainly() {
        let said = MicrophoneInstallOutcome.problem(couldNotRun: RawFailure(), wording: wording)
        XCTAssertFalse(said.contains("POSIX"))
        XCTAssertTrue(said.hasPrefix("The microphone could not be changed."))
        XCTAssertEqual(kept.all.count, 1)
    }

    func testTheSystemLogTakesAFailure() {
        SystemFailureLog().log("a test failure")
    }
}
