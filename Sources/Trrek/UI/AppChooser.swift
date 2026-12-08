import AppKit
import UniformTypeIdentifiers

/// The open panel for choosing apps from `/Applications`, shared by the paused apps list and the Edges tab.
@MainActor
enum AppChooser {
    /// Shows the panel like `SettingsPanels.present` and passes the chosen apps to `completion`; nothing is passed
    /// when it is cancelled. trrek itself is skipped by the callers.
    static func choose(
        title: String,
        allowsMultipleSelection: Bool,
        model: SettingsModel,
        completion: @escaping ([URL]) -> Void
    ) {
        let panel = NSOpenPanel()
        panel.title = title
        panel.prompt = String(localized: "Add", bundle: .main)
        panel.directoryURL = URL(fileURLWithPath: "/Applications", isDirectory: true)
        panel.allowedContentTypes = [.applicationBundle]
        panel.allowsMultipleSelection = allowsMultipleSelection
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        SettingsPanels.present(panel, from: model) { _ in completion(panel.urls) }
    }
}
