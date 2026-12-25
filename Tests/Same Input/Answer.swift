struct Answer: Sendable {
    enum Frame: Sendable { case length, chunks, end, cut, last, none, silent }

    var status: Int
    var fields: [Field]
    var frame: Frame
    var content: [UInt8]
}

extension Answer {
    init(_ random: inout Random) {
        status = random.pick([200, 200, 200, 201, 202, 203, 204, 206, 304, 400, 404, 418, 422, 500, 503, 599, 600, 999])
        fields = (0..<random.number(0...3)).map { _ in Field(answer: &random) }
        frame = random.pick([.length, .length, .length, .length, .chunks, .chunks, .chunks, .end, .cut, .silent])
        let size = random.pick([0, 1, 10, 300, 5000, 70_000])
        content = (0..<random.number(0...size)).map { _ in UInt8(truncatingIfNeeded: random.next()) }
        if status == 204 || status == 304 { (frame, content) = (.none, []) }
    }

    init(redirect random: inout Random) {
        status = random.pick([301, 302, 303, 307, 308])
        fields = [Field(name: "Location", value: Array(random.pick(["/new", "new", "/new?x=1", "?y=2", ""]).utf8))]
        frame = .last
        content = random.chance(30) ? Array("moved".utf8) : []
    }

    func keeps(_ method: String) -> Bool {
        switch status {
        case 307, 308: true
        case 301, 302: method != "POST"
        default: false
        }
    }

    var closes: Bool { frame == .end || frame == .last || frame == .cut || frame == .silent }

    var text: String { "answers \(status) \(fields.map(\.text)) \(frame) \(content.count) bytes" }

    func bytes(to method: String) -> [UInt8] {
        guard frame != .silent else { return [] }
        var bytes = Array("HTTP/1.1 \(status) Said\r\n".utf8)
        for field in fields { bytes += Array("\(field.name): ".utf8) + field.value + [13, 10] }
        switch frame {
        case .length: bytes += Array("Content-Length: \(content.count)\r\n".utf8)
        case .cut: bytes += Array("Content-Length: \(content.count + 10)\r\n".utf8)
        case .last: bytes += Array("Content-Length: \(content.count)\r\nConnection: close\r\n".utf8)
        case .chunks: bytes += Array("Transfer-Encoding: chunked\r\n".utf8)
        case .end: bytes += Array("Connection: close\r\n".utf8)
        case .none, .silent: break
        }
        bytes += [13, 10]
        guard method != "HEAD" else { return bytes }
        guard frame == .chunks else { return bytes + content }
        var rest = content[...]
        while !rest.isEmpty {
            let piece = rest.prefix(1000)
            bytes += Array("\(String(piece.count, radix: 16))\r\n".utf8) + piece + [13, 10]
            rest = rest.dropFirst(1000)
        }
        return bytes + Array("0\r\n\r\n".utf8)
    }
}
