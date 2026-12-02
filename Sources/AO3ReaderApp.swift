import SwiftUI

@main
struct AO3ReaderApp: App {
    @StateObject private var settings = AppSettings()
    @StateObject private var library = LibraryStore()
    @StateObject private var browser = WebHost()

    var body: some Scene {
        WindowGroup {
            RootView(settings: settings, library: library, browser: browser)
        }
    }
}

struct RootView: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject var library: LibraryStore
    @ObservedObject var browser: WebHost

    @State private var tab: Int = 0

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack {
                BrowserScreen(host: browser, settings: settings, library: library)
            }
            .tabItem { Label("浏览", systemImage: "safari") }
            .tag(0)

            NavigationStack {
                SearchScreen(onOpen: { url in
                    browser.load(url)
                    tab = 0
                })
            }
            .tabItem { Label("搜索", systemImage: "magnifyingglass") }
            .tag(1)

            NavigationStack {
                LibraryScreen(library: library, settings: settings)
            }
            .tabItem { Label("书架", systemImage: "books.vertical") }
            .tag(2)

            NavigationStack {
                SettingsScreen(settings: settings, browser: browser)
            }
            .tabItem { Label("设置", systemImage: "gearshape") }
            .tag(3)
        }
        .tint(.red)
        .onAppear {
            browser.apply(settings.style)
            browser.loadHomeIfNeeded()
        }
    }
}
