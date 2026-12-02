import SwiftUI

struct SearchScreen: View {
    var onOpen: (URL) -> Void

    @State private var keyword = ""

    var body: some View {
        Form {
            Section("关键词") {
                TextField("标题 / 作者 / 任意标签", text: $keyword)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.search)
                    .onSubmit { search() }
                Button("搜索作品") { search() }
                    .disabled(keyword.trimmingCharacters(in: .whitespaces).isEmpty)
            }

            Section("直接进入") {
                Button("首页") { open("https://archiveofourown.org/") }
                Button("最新作品") { open("https://archiveofourown.org/works?commit=Sort+by+newest") }
                Button("最多浏览") { open("https://archiveofourown.org/works?work_search%5Bsort_column%5D=hits") }
                Button("登录 / 注册") { open("https://archiveofourown.org/users/login") }
            }

            Section("常用标签") {
                Button("同人小说（F/M）") { open("https://archiveofourown.org/tags/F%2FM%20-%20Fandom/works") }
                Button("中文作品") { open("https://archiveofourown.org/works?work_search%5Blanguage%5D=zh") }
                Button("完结作品") { open("https://archiveofourown.org/works?work_search%5Bcomplete%5D=T") }
            }
        }
        .navigationTitle("搜索")
    }

    private func search() {
        let trimmed = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        var comps = URLComponents(string: "https://archiveofourown.org/works/search")
        comps?.queryItems = [
            URLQueryItem(name: "work_search[query]", value: trimmed),
            URLQueryItem(name: "commit", value: "Search")
        ]
        if let url = comps?.url {
            onOpen(url)
        }
    }

    private func open(_ string: String) {
        if let url = URL(string: string) {
            onOpen(url)
        }
    }
}
