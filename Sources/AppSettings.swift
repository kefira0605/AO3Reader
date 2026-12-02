import SwiftUI

struct ReaderStyle: Equatable {
    var fontSize: Double
    var lineHeight: Double
    var theme: String
    var readerMode: Bool
}

final class AppSettings: ObservableObject {
    static let themes: [(id: String, name: String)] = [
        ("dark", "夜色"),
        ("amoled", "纯黑"),
        ("paper", "纸白"),
        ("sepia", "羊皮纸"),
        ("ocean", "深海")
    ]

    @Published var fontSize: Double {
        didSet { save() }
    }
    @Published var lineHeight: Double {
        didSet { save() }
    }
    @Published var theme: String {
        didSet { save() }
    }
    @Published var readerMode: Bool {
        didSet { save() }
    }

    var style: ReaderStyle {
        ReaderStyle(fontSize: fontSize, lineHeight: lineHeight, theme: theme, readerMode: readerMode)
    }

    private let defaults = UserDefaults.standard

    init() {
        let d = UserDefaults.standard
        fontSize = d.object(forKey: "settings.fontSize") as? Double ?? 19
        lineHeight = d.object(forKey: "settings.lineHeight") as? Double ?? 1.75
        theme = d.string(forKey: "settings.theme") ?? "dark"
        readerMode = d.object(forKey: "settings.readerMode") as? Bool ?? true
    }

    private func save() {
        defaults.set(fontSize, forKey: "settings.fontSize")
        defaults.set(lineHeight, forKey: "settings.lineHeight")
        defaults.set(theme, forKey: "settings.theme")
        defaults.set(readerMode, forKey: "settings.readerMode")
    }
}
