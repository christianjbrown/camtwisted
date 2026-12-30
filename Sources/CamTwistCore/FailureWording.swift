import Foundation
import os

// Nobody using the app is shown an error's own text. What went wrong goes
// to the log, and the window gets a sentence written for a person.

/// An error whose description was written to be shown to a person.
public protocol PlainLanguageError: LocalizedError {}

/// Where the real reason for a failure goes.
public protocol FailureLogging: Sendable {
    func log(_ failure: String)
}

/// Writes to the unified log.
public struct SystemFailureLog: FailureLogging {
    private static let subsystem = "camtwisted"
    private static let category = "failures"
    private let logger = Logger(subsystem: subsystem, category: category)

    public init() {}

    public func log(_ failure: String) {
        logger.error("\(failure, privacy: .public)")
    }
}

/// Puts a failure into words for a person, and keeps the original in the log.
public struct FailureWording: Sendable {
    private let failures: FailureLogging

    public init(failures: FailureLogging) {
        self.failures = failures
    }

    /// The error's own sentence when it was written for a person, otherwise
    /// the one given.
    public func sentence(for error: Error, otherwise: String) -> String {
        failures.log(String(describing: error))
        return (error as? PlainLanguageError)?.errorDescription ?? otherwise
    }
}
