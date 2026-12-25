import OpenAPIRuntime

struct Content: Sendable {
    var pieces: [[UInt8]]
    var multiple: Bool
    var known: Bool
}

extension Content {
    init(_ random: inout Random) {
        let largest = random.pick([0, 1, 20, 20, 300, 5000, 40_000])
        pieces = (0..<random.number(0...4)).map { _ in
            (0..<random.number(0...largest)).map { _ in UInt8(truncatingIfNeeded: random.next()) }
        }
        multiple = random.chance(60)
        known = random.chance(50)
    }

    var text: String { "body \(pieces.map(\.count)) multiple \(multiple) known \(known)" }

    var body: HTTPBody {
        HTTPBody(
            Pieces(pieces: pieces),
            length: known ? .known(Int64(pieces.reduce(0) { $0 + $1.count })) : .unknown,
            iterationBehavior: multiple ? .multiple : .single
        )
    }
}
