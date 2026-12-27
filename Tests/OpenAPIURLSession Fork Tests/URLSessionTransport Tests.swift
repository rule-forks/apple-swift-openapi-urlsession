import Foundation
import HTTPTypes
import OpenAPIRuntime
import OpenAPIURLSession
import Testing

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

@Suite
struct `URLSessionTransport Tests` {

    struct Broken: Error {}

    static let request = HTTPRequest(method: .post, scheme: nil, authority: nil, path: "/a")

    @Test
    func `A refused connection throws the session's own error`() async throws {
        let transport = URLSessionTransport()
        let error = await #expect(throws: URLError.self) {
            _ = try await transport.send(Self.request, body: nil, baseURL: URL(string: "http://127.0.0.1:1")!, operationID: "a")
        }
        // On Windows the session does not report the refusal: the call ends at its request timeout, as the original's does.
        #if os(Windows)
            #expect(error?.code == .timedOut)
        #else
            #expect(error?.code == .cannotConnectToHost)
        #endif
    }

    @Test
    func `An error of the body reaches the caller of a whole call`() async throws {
        let transport = URLSessionTransport(configuration: .init(httpBodyProcessingMode: .buffered))
        let body = HTTPBody(
            AsyncThrowingStream<HTTPBody.ByteChunk, any Error> { $0.finish(throwing: Broken()) },
            length: .unknown
        )
        await #expect(throws: Broken.self) {
            _ = try await transport.send(Self.request, body: body, baseURL: URL(string: "http://127.0.0.1:1")!, operationID: "a")
        }
    }

    @Test
    func `An answer that is no HTTP is refused`() async throws {
        let transport = URLSessionTransport()
        let error = await #expect(throws: (any Error).self) {
            _ = try await transport.send(
                HTTPRequest(method: .get, scheme: nil, authority: nil, path: ""),
                body: nil,
                baseURL: URL(string: "data:text/plain,hello")!,
                operationID: "a"
            )
        }
        #expect(error.map { "\($0)" }?.hasPrefix("Received a non-HTTP response") == true)
    }

    @Test
    func `A cancelled call throws before it is sent`() async throws {
        let call = Task {
            withUnsafeCurrentTask { $0?.cancel() }
            _ = try await URLSessionTransport().send(Self.request, body: nil, baseURL: URL(string: "http://127.0.0.1:1")!, operationID: "a")
        }
        await #expect(throws: CancellationError.self) { try await call.value }
    }
}
