import CoreGraphics

/// Posts synthetic keyboard events stamped as trrek's own.
public struct KeyPoster: KeyPosting {
    public init() {}

    public func press(keyCode: CGKeyCode, flags: CGEventFlags) {
        post(keyCode, down: true, flags: flags)
        post(keyCode, down: false, flags: flags)
    }

    public func modifierDown(_ keyCode: CGKeyCode, flags: CGEventFlags) {
        post(keyCode, down: true, flags: flags)
    }

    public func modifierUp(_ keyCode: CGKeyCode) {
        post(keyCode, down: false, flags: [])
    }

    private func post(_ keyCode: CGKeyCode, down: Bool, flags: CGEventFlags) {
        guard let event = CGEvent(keyboardEventSource: EventStamp.source, virtualKey: keyCode, keyDown: down) else {
            return
        }
        event.flags = flags
        EventStamp.stampAndPost(event)
    }
}
