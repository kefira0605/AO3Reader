import SwiftUI
import WebKit

struct SettingsScreen: View {
    @ObservedObject var settings: AppSettings
    @ObservedObject var browser: WebHost

    @State private var showCleared = false

    var body: some View {
        Form {
            Section("阅读") {
                HStack {
                    Text("字号")
                    Slider(value: $settings.fontSize, in: 14...30, step: 1)
                    Text("\(Int(settings.fontSize))")
                        .monospacedDigit()
                        .frame(width: 30)
                }
                HStack {
                    Text("行距")
                    Slider(value: $settings.lineHeight, in: 1.3...2.3, step: 0.05)
                    Text(String(format: "%.2f", settings.lineHeight))
                        .monospacedDigit()
                        .frame(width: 40)
                }
                Picker("主题", selection: $settings.theme) {
                    ForEach(AppSettings.themes, id: \.id) { item in
                        Text(item.name).tag(item.id)
                    }
                }
                Toggle("阅读模式", isOn: $settings.readerMode)
            }

            Section("账号") {
                Button("打开 AO3 登录页") {
                    if let url = URL(string: "https://archiveofourown.org/users/login") {
                        browser.load(url)
                    }
                }
                Button("清除 Cookie / 登录状态", role: .destructive) {
                    clearCookies()
                }
            }

            Section("关于") {
                LabeledContent("版本", value: "1.0.0")
                LabeledContent("性质", value: "第三方非官方客户端")
                Text("所有作品内容与账号数据均来自 archiveofourown.org，本应用仅做浏览与排版优化，不存储、不上传任何作品。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("设置")
        .alert("已清除登录状态", isPresented: $showCleared) {
            Button("好", role: .cancel) {}
        }
    }

    private func clearCookies() {
        let store = WKWebsiteDataStore.default()
        let types: Set<String> = [
            WKWebsiteDataTypeCookies,
            WKWebsiteDataTypeLocalStorage,
            WKWebsiteDataTypeSessionStorage,
            WKWebsiteDataTypeDiskCache,
            WKWebsiteDataTypeMemoryCache
        ]
        store.removeData(ofTypes: types, modifiedSince: Date(timeIntervalSince1970: 0)) {
            DispatchQueue.main.async {
                showCleared = true
                browser.reload()
            }
        }
    }
}
