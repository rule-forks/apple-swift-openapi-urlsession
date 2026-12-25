import Foundation

#if canImport(Glibc)
    import Glibc
#endif

struct Wire {
    struct Request {
        var method: String
        var text: String
    }

    let connection: Int32
    var held: [UInt8] = []

    mutating func request() -> Request? {
        guard let first = line() else { return nil }
        var fields: [String] = []
        var (length, chunked) = (0, false)
        while let next = line(), !next.isEmpty {
            let text = String(decoding: next, as: UTF8.self)
            let name = text.prefix { $0 != ":" }.lowercased()
            let value = text.dropFirst(name.count + 1).drop { $0 == " " }
            switch name {
            case "host": continue
            case "user-agent" where value.contains("CFNetwork") || value.contains("curl"): continue
            case "content-length": length = Int(value) ?? 0
            case "transfer-encoding": chunked = value.lowercased() == "chunked"
            default: break
            }
            fields.append(next.map { $0 < 0x80 ? String(UnicodeScalar($0)) : "<\($0)>" }.joined())
        }
        var body: [UInt8] = []
        if chunked {
            while let size = line().flatMap({ Int(String(decoding: $0, as: UTF8.self), radix: 16) }) {
                guard let piece = take(size), line() != nil else { return nil }
                if size == 0 { break }
                body += piece
            }
        } else {
            guard let whole = take(length) else { return nil }
            body = whole
        }
        let head = String(decoding: first, as: UTF8.self)
        return Request(
            method: String(head.prefix { $0 != " " }),
            text: "heard \(head.debugDescription) \(fields.sorted()) \(body.count) bytes \(Text.digest(body))"
        )
    }

    func write(_ bytes: [UInt8]) -> Bool {
        var sent = 0
        while sent < bytes.count {
            let count = bytes.withUnsafeBytes { send(connection, $0.baseAddress! + sent, bytes.count - sent, 0) }
            guard count > 0 else { return false }
            sent += count
        }
        return true
    }

    private mutating func line() -> [UInt8]? {
        while true {
            if let end = held.firstIndex(of: 10) {
                let line = held[..<end]
                held.removeSubrange(...end)
                return Array(line.last == 13 ? line.dropLast() : line)
            }
            guard fill() else { return nil }
        }
    }

    private mutating func take(_ count: Int) -> [UInt8]? {
        while held.count < count { guard fill() else { return nil } }
        defer { held.removeFirst(count) }
        return Array(held.prefix(count))
    }

    private mutating func fill() -> Bool {
        var buffer = [UInt8](repeating: 0, count: 65536)
        let count = recv(connection, &buffer, buffer.count, 0)
        guard count > 0 else { return false }
        held += buffer[..<count]
        return true
    }
}
