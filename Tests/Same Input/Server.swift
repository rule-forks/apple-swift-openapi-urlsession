import Foundation

#if canImport(Glibc)
    import Glibc
#endif

final class Server: @unchecked Sendable {
    static let shared = Server()

    let port: UInt16

    private let lock = NSLock()
    private var answers: [Answer] = []
    private var requests: [String] = []

    private init() {
        #if canImport(Glibc)
            let listener = socket(AF_INET, Int32(SOCK_STREAM.rawValue), 0)
        #else
            let listener = socket(AF_INET, SOCK_STREAM, 0)
        #endif
        signal(SIGPIPE, SIG_IGN)
        var address = sockaddr_in()
        address.sin_family = sa_family_t(AF_INET)
        address.sin_addr.s_addr = inet_addr("127.0.0.1")
        var size = socklen_t(MemoryLayout<sockaddr_in>.size)
        let bound = withUnsafeMutablePointer(to: &address) { pointer in
            pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { pointer in
                bind(listener, pointer, size) == 0 && listen(listener, 64) == 0 && getsockname(listener, pointer, &size) == 0
            }
        }
        guard bound else { fatalError("no local server: \(errno)") }
        port = UInt16(bigEndian: address.sin_port)
        Thread.detachNewThread { [self] in
            while true {
                let connection = accept(listener, nil, nil)
                guard connection >= 0 else { continue }
                Thread.detachNewThread { [self] in serve(connection) }
            }
        }
    }

    func play(_ answers: [Answer]) {
        lock.withLock { (self.answers, requests) = (answers, []) }
    }

    func heard() -> [String] {
        lock.withLock { requests }
    }

    private func serve(_ connection: Int32) {
        var one: Int32 = 1
        setsockopt(connection, Int32(IPPROTO_TCP), TCP_NODELAY, &one, socklen_t(MemoryLayout<Int32>.size))
        defer { close(connection) }
        var wire = Wire(connection: connection)
        while let request = wire.request() {
            let answer: Answer? = lock.withLock {
                requests.append(request.text)
                return answers.count > 1 ? answers.removeFirst() : answers.first
            }
            guard let answer else { return }
            guard wire.write(answer.bytes(to: request.method)), !answer.closes else { return }
        }
    }
}
