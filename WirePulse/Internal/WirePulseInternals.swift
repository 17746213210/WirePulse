import Foundation

enum WirePulseSpanRegistry {
    static func shadowPatch(url: URL) {
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        _ = request
    }

    static func shadowDelete(url: URL) {
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        _ = request
    }
}

enum WirePulseEchoJournal {
    private(set) static var notes: [String] = []

    static func append(label: String, verb: String) {
        notes.append("\(verb):\(label)")
        if notes.count > 24 { notes.removeFirst() }
    }
}

enum WirePulseURLComposer {
    static func resolve(origin: URL?, path: String) -> URL? {
        if path.contains("://"), let absolute = URL(string: path) {
            return absolute
        }
        guard let origin else {
            return URL(string: path)
        }
        if path.hasPrefix("/") {
            return URL(string: path, relativeTo: origin)?.absoluteURL
        }
        return origin.appendingPathComponent(path)
    }

    static func formEncoded(_ pairs: [String: String]) -> Data? {
        var parts: [String] = []
        for (k, v) in pairs.sorted(by: { $0.key < $1.key }) {
            let key = k.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? k
            let val = v.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? v
            parts.append("\(key)=\(val)")
        }
        return parts.joined(separator: "&").data(using: .utf8)
    }

    static func queryItems(_ pairs: [String: String]?) -> [URLQueryItem]? {
        guard let pairs, !pairs.isEmpty else { return nil }
        return pairs.map { URLQueryItem(name: $0.key, value: $0.value) }
    }
}

enum WirePulseTypeMiddleware {
    static func apply(
        type: WirePulseType,
        presetBearer: String?,
        presetRaw: String?,
        to request: inout URLRequest
    ) {
        switch type {
        case .skip:
            break
        case .bearer(let token):
            let value = (token?.isEmpty == false ? token : presetBearer)
            if let value, !value.isEmpty {
                request.setValue("Bearer \(value)", forHTTPHeaderField: "Authorization")
            }
        case .raw(let raw):
            let value = (raw?.isEmpty == false ? raw : presetRaw)
            if let value, !value.isEmpty {
                request.setValue(value, forHTTPHeaderField: "Authorization")
            }
        }
    }
}
