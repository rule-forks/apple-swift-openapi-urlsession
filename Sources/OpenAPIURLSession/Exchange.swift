import Byte
import Foundation
import HTTP
import HTTP_Client
import HTTP_Client_Foundation_Integration
import IETF_RFC_9110
import OpenAPIRuntime

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

struct Exchange: Sendable {
    let request: URLRequest

    let streaming: HTTP.Client.Streaming

    let failure: Failure

    init(_ request: URLRequest, over session: URLSession) {
        let failure = Failure()
        self.request = request
        self.failure = failure
        self.streaming = .foundation(
            session: session,
            redirects: .session,
            adjusting: { $0 = request },
            failing: { failure.record($0) }
        )
    }
}

extension Exchange {
    func message<Content>(holding content: Content?) -> IETF.RFC.`9110`.Message.Request<Content> {
        .init(
            method: .init(rawValue: request.httpMethod ?? "GET") ?? .get,
            target: .init(unchecked: request.url?.absoluteString ?? "/"),
            content: content
        )
    }

    func body(_ body: HTTPBody) -> HTTP.Client.Body {
        HTTP.Client.Body(iteration: body.iterationBehavior == .multiple ? .multiple : .single) {
            var pieces = body.makeAsyncIterator()
            return HTTP.Client.Reader { () async throws(HTTP.Client.Error) -> [Byte]? in
                do throws(any Swift.Error) {
                    return try await pieces.next(isolation: #isolation).map { [Byte](bitPatterns: $0) }
                } catch {
                    failure.record(error)
                    throw .interrupted
                }
            }
        }
    }

    func cause(of error: HTTP.Client.Error) -> any Swift.Error {
        switch failure.first ?? error {
        case is CancellationError, is HTTP.Client.Body.Error: URLError(.cancelled)
        case HTTP.Client.Error.malformed: URLSessionTransportError.notHTTPResponse
        case let cause: cause
        }
    }
}
