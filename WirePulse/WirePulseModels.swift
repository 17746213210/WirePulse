import Foundation

public enum WirePulseError: Error, LocalizedError {
    case invalidURL
    case httpStatus(Int)
    case emptyBody
    case transport(Error)

    public var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL."
        case .httpStatus(let code): return "HTTP status \(code)."
        case .emptyBody: return "Empty body."
        case .transport(let err): return err.localizedDescription
        }
    }
}

public enum WirePulseType {
    /// 不带 Authorization，不读 preset
    case skip
    /// Bearer；字符串为空时使用 presetBearer
    case bearer(String? = nil)
    /// Authorization 原样；字符串为空时使用 presetRawAuthorization
    case raw(String? = nil)
}

public struct WirePulsePayload {
    public let statusCode: Int
    public let rawBody: Data
    public let text: String?
    public let json: Any?

    public init(statusCode: Int, rawBody: Data) {
        self.statusCode = statusCode
        self.rawBody = rawBody
        self.text = String(data: rawBody, encoding: .utf8)
        if let obj = try? JSONSerialization.jsonObject(with: rawBody) {
            self.json = obj
        } else {
            self.json = nil
        }
    }
}
