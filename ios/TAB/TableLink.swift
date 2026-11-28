import Foundation

struct MenuItem: Decodable, Identifiable {
    let id: String
    let name: String
    let description: String
    let price: Int
    let category: String
}

struct TableMenu: Decodable {
    struct Venue: Decodable {
        let name: String
        let area: String
    }

    let code: String
    let label: String
    let venue: Venue
    let menu: [MenuItem]

    var categories: [String] {
        menu.map(\.category).reduce(into: [String]()) { categories, category in
            if !categories.contains(category) { categories.append(category) }
        }
    }
}

enum TableLink {
    static let host = Bundle.main.object(forInfoDictionaryKey: "TABWebHost") as? String
        ?? "tab.orangetoweranalytics.com"

    static let home = URL(string: "https://\(host)/")!
    static let catalogURL = home.appendingPathComponent("tab-tables.json")
    static let sample = orderingURL(code: "a7k2")

    static func code(from url: URL) -> String? {
        guard url.scheme == "https", url.host == host, url.port == nil,
              url.user == nil, url.password == nil,
              url.path.isEmpty || url.path == "/" else { return nil }
        let parameters = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        let tables = parameters.filter { $0.name == "table" }
        guard tables.count == 1, let code = tables[0].value,
              code.range(of: "^[a-z0-9]{4,32}$", options: .regularExpression) != nil
        else { return nil }
        return code
    }

    static func orderingURL(code: String, item: String? = nil) -> URL {
        var components = URLComponents(url: home, resolvingAgainstBaseURL: false)!
        var query = [URLQueryItem(name: "table", value: code)]
        if let item { query.append(URLQueryItem(name: "item", value: item)) }
        components.queryItems = query
        return components.url!
    }

    static func loadMenu(code: String) async throws -> TableMenu? {
        let (data, response) = try await URLSession.shared.data(from: catalogURL)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode([TableMenu].self, from: data)
            .first { $0.code == code }
    }
}
