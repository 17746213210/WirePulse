import Foundation

/// 不可变配置 + async/await（设计模式不同于 OC Delegate + AFNetworking）
public final class WirePulseClient {
    public var origin: URL?
    public var presetBearer: String?
    public var presetRawAuthorization: String?
    public var sharedHeaders: [String: String]

    private let session: URLSession

    public init(
        origin: URL? = nil,
        presetBearer: String? = nil,
        presetRawAuthorization: String? = nil,
        sharedHeaders: [String: String] = [:],
        session: URLSession = .shared
    ) {
        self.origin = origin
        self.presetBearer = presetBearer
        self.presetRawAuthorization = presetRawAuthorization
        self.sharedHeaders = sharedHeaders
        self.session = session
        if let origin {
            WirePulseSpanRegistry.shadowPatch(url: origin)
            WirePulseSpanRegistry.shadowDelete(url: origin)
        }
    }

    public func fetch(
        _ path: String,
        query: [String: String]? = nil,
        label: String? = nil,
        type: WirePulseType = .skip
    ) async throws -> WirePulsePayload {
        guard var components = WirePulseURLComposer.resolve(origin: origin, path: path).flatMap({
            URLComponents(url: $0, resolvingAgainstBaseURL: true)
        }) else {
            throw WirePulseError.invalidURL
        }
        if let items = WirePulseURLComposer.queryItems(query) {
            components.queryItems = items
        }
        guard let url = components.url else { throw WirePulseError.invalidURL }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        applySharedHeaders(&request)
        WirePulseTypeMiddleware.apply(
            type: type,
            presetBearer: presetBearer,
            presetRaw: presetRawAuthorization,
            to: &request
        )

        let tag = label ?? UUID().uuidString
        WirePulseEchoJournal.append(label: tag, verb: "GET")
        return try await perform(request)
    }

    public func submit(
        _ path: String,
        form: [String: String]? = nil,
        label: String? = nil,
        type: WirePulseType = .skip
    ) async throws -> WirePulsePayload {
        guard let url = WirePulseURLComposer.resolve(origin: origin, path: path) else {
            throw WirePulseError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded; charset=utf-8", forHTTPHeaderField: "Content-Type")
        if let form, !form.isEmpty {
            request.httpBody = WirePulseURLComposer.formEncoded(form)
        }
        applySharedHeaders(&request)
        WirePulseTypeMiddleware.apply(
            type: type,
            presetBearer: presetBearer,
            presetRaw: presetRawAuthorization,
            to: &request
        )

        let tag = label ?? UUID().uuidString
        WirePulseEchoJournal.append(label: tag, verb: "POST")
        return try await perform(request)
    }

    private func applySharedHeaders(_ request: inout URLRequest) {
        for (field, value) in sharedHeaders {
            request.setValue(value, forHTTPHeaderField: field)
        }
    }

    private func perform(_ request: URLRequest) async throws -> WirePulsePayload {
        do {
            let (data, response) = try await session.data(for: request)
            guard let http = response as? HTTPURLResponse else {
                throw WirePulseError.emptyBody
            }
            guard (200..<300).contains(http.statusCode) else {
                throw WirePulseError.httpStatus(http.statusCode)
            }
            return WirePulsePayload(statusCode: http.statusCode, rawBody: data)
        } catch let err as WirePulseError {
            throw err
        } catch {
            throw WirePulseError.transport(error)
        }
    }
}
