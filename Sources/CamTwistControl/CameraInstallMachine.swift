import CamTwistCore
import Foundation

/// The steps the virtual camera goes through while it is put on this Mac or
/// taken away. The system's requests and its capture devices feed it events.
public struct CameraInstallMachine: Equatable {
    static let installFailure =
        "The camera could not be installed. Check CamTwisted is in your Applications folder, then try again."
    static let removeFailure = "The camera could not be removed. Restart your Mac, then try again."

    public private(set) var state: CameraInstallState = .unknown
    /// Whether the request in hand takes the camera away rather than putting it in.
    private var isRemoving = false

    public init() {}

    /// Brings the state in line with whether the system lists the camera.
    public mutating func refresh(cameraIsPresent: Bool) {
        if state == .installing { return }
        if state == .needsApproval, !cameraIsPresent { return }
        if cameraIsPresent {
            state = .installed
        } else if state == .installed {
            state = .unknown
        }
    }

    public mutating func beginInstall() {
        state = .installing
        isRemoving = false
    }

    public mutating func beginRemove() {
        state = .installing
        isRemoving = true
    }

    public mutating func needsApproval() {
        state = .needsApproval
    }

    /// The system finished the request. `completed` is false when it still
    /// waits on a restart or on approval.
    public mutating func finished(completed: Bool) {
        if isRemoving {
            // Gone, or gone once the Mac next restarts.
            isRemoving = false
            state = .unknown
            return
        }
        state = completed ? .installed : .needsApproval
    }

    public mutating func failed(_ error: Error, wording: FailureWording) {
        let fallback = isRemoving ? Self.removeFailure : Self.installFailure
        isRemoving = false
        state = .failed(wording.sentence(for: error, otherwise: fallback))
    }
}
