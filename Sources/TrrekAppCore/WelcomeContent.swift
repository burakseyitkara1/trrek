import TrrekEngine

/// One of the welcome window's edge cards.
public struct WelcomeCard: Equatable, Sendable {
    public var edge: Edge
    public var action: EdgeAction
    /// "Right edge — Volume"; the action is named as the diagram and the settings window name it.
    public var title: String
    /// One short line on how to use the edge.
    public var detail: String
    /// The edge is set to `action` but does nothing until Accessibility is granted.
    public var needsAccessibility: Bool

    public init(edge: Edge, action: EdgeAction, title: String, detail: String, needsAccessibility: Bool = false) {
        self.edge = edge
        self.action = action
        self.title = title
        self.detail = detail
        self.needsAccessibility = needsAccessibility
    }
}

/// What the welcome window says about each edge.
public enum WelcomeContent {
    /// The right, left, top and bottom edge cards for `settings`: each names the edge's action, and an edge set to
    /// the keyboard backlight shows media control while the backlight bridge is unavailable. Without Accessibility,
    /// a card still names the configured action but says it needs the permission (the diagram shows it off).
    public static func cards(
        for settings: Settings,
        backlightAvailable: Bool,
        accessibilityTrusted: Bool
    ) -> [WelcomeCard] {
        let edges = EdgeActions.diagram(
            settings: settings,
            backlightAvailable: backlightAvailable,
            accessibilityTrusted: true
        )
        return [
            card(.right, edges.right, accessibilityTrusted),
            card(.left, edges.left, accessibilityTrusted),
            card(.top, edges.top, accessibilityTrusted),
            card(.bottom, edges.bottom, accessibilityTrusted)
        ]
    }

    private static func card(_ edge: Edge, _ action: EdgeAction, _ trusted: Bool) -> WelcomeCard {
        let gated = ConfigMapper.gated(action, accessibilityTrusted: trusted) != action
        return WelcomeCard(
            edge: edge,
            action: action,
            title: title(of: edge, action: SettingsLabels.title(for: action)),
            detail: gated ? String(localized: "Needs Accessibility access.", bundle: .main) : detail(for: action),
            needsAccessibility: gated
        )
    }

    /// "Right edge — Volume"; a whole phrase per edge, so a translation can order and inflect it freely.
    private static func title(of edge: Edge, action: String) -> String {
        switch edge {
        case .left: String(localized: "Left edge — \(action)", bundle: .main)
        case .right: String(localized: "Right edge — \(action)", bundle: .main)
        case .top: String(localized: "Top edge — \(action)", bundle: .main)
        case .bottom: String(localized: "Bottom edge — \(action)", bundle: .main)
        }
    }

    // A flat, exhaustive mapping reads best as one switch.
    // swiftlint:disable:next cyclomatic_complexity
    private static func detail(for action: EdgeAction) -> String {
        switch action {
        case .volume: String(localized: "Slide to turn the sound up or down.", bundle: .main)
        case .brightness: String(localized: "Slide to brighten or dim the display.", bundle: .main)
        case .keyboardBacklight: String(localized: "Slide to brighten or dim the keys.", bundle: .main)
        case .switchApps: String(localized: "Slide to pick an app, lift to switch.", bundle: .main)
        case .switchTabs: String(localized: "Slide to move to the next or previous tab.", bundle: .main)
        case .switchDesktops: String(localized: "Slide to move to the next or previous desktop.", bundle: .main)
        case .scrubVideo: String(localized: "Slide to step through a video.", bundle: .main)
        case .media: String(localized: "Slide to skip, double-tap to play.", bundle: .main)
        case .zoom: String(localized: "Slide to zoom in or out.", bundle: .main)
        case .undoRedo: String(localized: "Slide back to undo, forward to redo.", bundle: .main)
        case .off: String(localized: "Does nothing.", bundle: .main)
        }
    }
}
