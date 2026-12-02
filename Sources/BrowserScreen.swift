import SwiftUI
import WebKit

struct BrowserScreen: View {
    @ObservedObject var host: WebHost
    @ObservedObject var settings: AppSettings
    @ObservedObject var library: LibraryStore

    @State private var showPanel = false
    @State private var showAlert = false
    @State private var alertText = ""

    var body: some View {
        BrowserWebView(host: host)
            .ignoresSafeArea(edges: .bottom)
            .overlay(alignment: .top) {
                if host.progress > 0 && host.progress < 1 {
                    ProgressView(value: host.progress)
                        .progressViewStyle(.linear)
                        .tint(.red)
                }
            }
            .safeAreaInset(edge: .bottom) {
                HStack {
                    barButton("chevron.left", enabled: host.canGoBack) { host.goBack() }
                    Spacer()
                    barButton("chevron.right", enabled: host.canGoForward) { host.goForward() }
                    Spacer()
                    barButton("arrow.clockwise", enabled: true) { host.reload() }
                    Spacer()
                    barButton(isSaved ? "bookmark.fill" : "bookmark", enabled: host.currentURL != nil) {
                        saveCurrent()
                    }
                    Spacer()
                    barButton("textformat.size", enabled: true) { showPanel = true }
                }
                .padding(.horizontal, 22)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial)
            }
            .navigationTitle(host.pageTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        if let url = URL(string: "https://archiveofourown.org/users/login") {
                            host.load(url)
                        }
                    } label: {
                        Image(systemName: "person.crop.circle")
                    }
                }
            }
            .sheet(isPresented: $showPanel) {
                StylePanel(settings: settings, host: host)
            }
            .alert(alertText, isPresented: $showAlert) {
                Button("好", role: .cancel) {}
            }
            .onAppear { host.apply(settings.style) }
            .onChange(of: settings.style) { _, newValue in
                host.apply(newValue)
            }
    }

    private var isSaved: Bool {
        guard let url = host.currentURL?.absoluteString else { return false }
        return library.contains(url: url)
    }

    private func saveCurrent() {
        guard let url = host.currentURL?.absoluteString else { return }
        if isSaved {
            library.remove(url: url)
            alertText = "已从书架移除"
        } else {
            library.add(title: host.pageTitle, url: url)
            alertText = "已加入书架"
        }
        showAlert = true
    }

    private func barButton(_ name: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: name)
                .font(.system(size: 17, weight: .medium))
                .frame(width: 38, height: 34)
        }
        .disabled(!enabled)
    }
}

struct StylePanel: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject var host: WebHost

    var body: some View {
        NavigationStack {
            Form {
                Section("字号 \(Int(settings.fontSize)) pt") {
                    Slider(value: $settings.fontSize, in: 14...30, step: 1)
                }

                Section("行距 \(String(format: "%.2f", settings.lineHeight))") {
                    Slider(value: $settings.lineHeight, in: 1.3...2.3, step: 0.05)
                }

                Section("主题") {
                    Picker("主题", selection: $settings.theme) {
                        ForEach(AppSettings.themes, id: \.id) { item in
                            Text(item.name).tag(item.id)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Toggle("阅读模式（隐藏网页头尾）", isOn: $settings.readerMode)
                }
            }
            .navigationTitle("阅读设置")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: settings.style) { _, newValue in
                host.apply(newValue)
            }
        }
        .presentationDetents([.medium, .large])
    }
}
