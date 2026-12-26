import Foundation
import HTTPTypes
import OpenAPIRuntime
import OpenAPIURLSession

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

struct Call: Sendable {
    var method: String
    var base: String
    var path: String?
    var fields: [Field]
    var body: Content?
    var answers: [Answer]
}

extension Call {
    init(_ random: inout Random) {
        method = random.pick(["GET", "GET", "POST", "POST", "PUT", "PATCH", "DELETE", "HEAD", "OPTIONS", "QUERY"])
        base = random.pick(["", "", "/", "/api", "/api/", "/a%20b", "/api?key=1", "/api#part"])
        path = random.chance(3) ? nil : Text.path(&random)
        fields = (0..<random.number(0...4)).map { _ in Field(request: &random) }
        body = ["GET", "HEAD"].contains(method) || random.chance(30) ? nil : Content(&random)
        answers = (0..<(random.chance(15) ? random.number(1...3) : 0)).map { _ in Answer(redirect: &random) }
        answers.append(Answer(&random))
    }

    var text: String {
        let head = "\(method) \(base.debugDescription) + \(path.debugDescription)"
        let parts = fields.map(\.text) + [body?.text ?? "no body"] + answers.map(\.text)
        return ([head] + parts).joined(separator: "\n")
    }

    func sent(_ mode: URLSessionTransport.Configuration.HTTPBodyProcessingMode) throws -> String {
        try waited {
            Server.shared.play(answers)
            let result = await outcome(mode)
            return ([result] + Server.shared.heard()).joined(separator: "\n")
        }
    }

    private func outcome(_ mode: URLSessionTransport.Configuration.HTTPBodyProcessingMode) async -> String {
        // A session sends again by itself what found no answer on a connection it had used before.
        let alone = answers.contains { $0.frame == .silent }
        let session = alone ? Self.session() : Self.shared
        defer { if alone { session.finishTasksAndInvalidate() } }
        let transport = URLSessionTransport(configuration: .init(session: session, httpBodyProcessingMode: mode))
        var request = HTTPRequest(method: .init(method)!, scheme: nil, authority: nil, path: path)
        for field in fields { request.headerFields.append(HTTPField(name: .init(field.name)!, value: field.value)) }
        do {
            let (response, body) = try await transport.send(
                request,
                body: body?.body,
                baseURL: URL(string: "http://127.0.0.1:\(Server.shared.port)\(base)")!,
                operationID: "call"
            )
            let names = response.headerFields.map { "\($0.name.rawName): \($0.withUnsafeBytesOfValue { Array($0) })" }.sorted()
            let head = "\(response.status.code) \(names)"
            guard let body else { return head + " no body" }
            let given = head + " length \(body.length) \(body.iterationBehavior)"
            var bytes: [UInt8] = []
            do {
                for try await piece in body { bytes += piece }
            } catch {
                return given + " broken: \(Self.kind(of: error))"
            }
            return given + " \(bytes.count) bytes \(Text.digest(bytes))"
        } catch {
            return "failed: \(Self.kind(of: error))"
        }
    }

    private static let shared = session()

    private static func session() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 10
        // A cache would carry one call's answer or permanent redirect into the next, at a moment each side picks by itself.
        configuration.urlCache = nil
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        return URLSession(configuration: configuration)
    }

    private static func kind(of error: any Error) -> String {
        if let error = error as? URLError { return "URLError \(error.code.rawValue)" }
        if error is CancellationError { return "cancelled" }
        return "\(error)".replacingOccurrences(of: ":\(Server.shared.port)", with: "")
    }
}
