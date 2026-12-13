import Foundation

struct Item: Identifiable, Codable, Equatable {
    var id = UUID().uuidString
    var text: String
    var priority = 1
    var created = timestamp()
    var updated = timestamp()
    var completed: Int64?
}
func timestamp() -> Int64 { Int64(Date().timeIntervalSince1970 * 1000) }

struct ListFile: Codable, Equatable {
    var version = 1
    var items: [Item] = []
    var sort = "Priority"
    static func read(_ url: URL) throws -> ListFile {
        let f = try JSONDecoder().decode(ListFile.self, from: Data(contentsOf: url))
        guard f.version == 1, ["Priority","Newest first"].contains(f.sort),
              Set(f.items.map(\.id)).count == f.items.count,
              f.items.allSatisfy({ !$0.id.isEmpty && !$0.text.cleaned.isEmpty && (0...2).contains($0.priority) }) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        return f
    }
    func write(_ url: URL) throws {
        let enc = JSONEncoder()
        enc.outputFormatting = [.sortedKeys,.prettyPrinted]
        try enc.encode(self).write(to:url, options:.atomic)
    }
    func merge(_ file: ListFile) -> (ListFile, Int) {
        var result = self
        if items.isEmpty { result.sort = file.sort }
        var changes = 0
        let positions = Dictionary(uniqueKeysWithValues:items.enumerated().map { ($1.id,$0) })
        for item in file.items {
            if let i = positions[item.id] {
                if item.updated <= items[i].updated { continue }
                result.items[i] = item
            } else { result.items.append(item) }
            changes += 1
        }
        return (result,changes)
    }
    func rows(_ done: Bool, _ query: String) -> [Item] {
        items.filter { ($0.completed != nil) == done && (query.isEmpty || $0.text.localizedCaseInsensitiveContains(query)) }
        .sorted { a,b in
            if done { return (a.completed ?? 0) > (b.completed ?? 0) }
            if sort == "Priority", a.priority != b.priority { return a.priority > b.priority }
            return a.created > b.created
        }
    }
}
extension String { var cleaned: String { trimmingCharacters(in: .whitespacesAndNewlines) } }
