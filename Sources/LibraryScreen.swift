import SwiftUI

struct LibraryItem: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var url: String
    var added = Date()
}

final class LibraryStore: ObservableObject {
    @Published var items: [LibraryItem] = []

    private let key = "library.items.v1"

    init() {
        load()
    }

    func load() {
        guard let data = UserDefaults.standard.data(forKey: key) else { return }
        if let decoded = try? JSONDecoder().decode([LibraryItem].self, from: data) {
            items = decoded
        }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    func add(title: String, url: String) {
        guard !contains(url: url) else { return }
        items.insert(LibraryItem(title: title.isEmpty ? "未命名作品" : title, url: url), at: 0)
        persist()
    }

    func remove(url: String) {
        items.removeAll { $0.url == url }
        persist()
    }

    func remove(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        persist()
    }

    func contains(url: String) -> Bool {
        items.contains { $0.url == url }
    }
}

struct LibraryScreen: View {
    @ObservedObject var library: LibraryStore
    @ObservedObject var settings: AppSettings

    @State private var reading: LibraryItem?

    var body: some View {
        List {
            if library.items.isEmpty {
                Text("书架还是空的。在浏览页点右下角的书签图标即可收藏。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            ForEach(library.items) { item in
                Button {
                    reading = item
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.title)
                            .font(.body)
                            .foregroundStyle(.primary)
                            .lineLimit(2)
                        Text(item.url)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            .onDelete { library.remove(at: $0) }
        }
        .navigationTitle("书架")
        .sheet(item: $reading) { item in
            ReaderSheet(item: item, settings: settings, library: library)
        }
    }
}

struct ReaderSheet: View {
    let item: LibraryItem
    @ObservedObject var settings: AppSettings
    @ObservedObject var library: LibraryStore

    @Environment(\.dismiss) private var dismiss
    @StateObject private var host = WebHost()

    var body: some View {
        NavigationStack {
            BrowserWebView(host: host)
                .ignoresSafeArea(edges: .bottom)
                .navigationTitle(host.pageTitle)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("关闭") { dismiss() }
                    }
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            library.remove(url: item.url)
                            dismiss()
                        } label: {
                            Image(systemName: "bookmark.slash")
                        }
                    }
                }
                .onAppear {
                    host.apply(settings.style)
                    if let url = URL(string: item.url) {
                        host.load(url)
                    }
                }
        }
    }
}
