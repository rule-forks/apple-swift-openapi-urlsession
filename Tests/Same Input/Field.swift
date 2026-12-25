struct Field: Sendable {
    var name: String
    var value: [UInt8]
}

extension Field {
    init(request random: inout Random) {
        name = random.pick(["X-One", "x-one", "X-Two", "Accept", "Cookie", "cookie", "Content-Type", "Authorization", "User-Agent", "Accept-Language"])
        value = Text.value(&random)
    }

    init(answer random: inout Random) {
        name = random.pick(["X-One", "x-one", "X-Two", "Content-Type", "ETag", "Vary", "Cache-Control", "Content-Language"])
        value = Text.value(&random)
    }

    var text: String { "\(name): \(String(decoding: value, as: UTF8.self).debugDescription) \(value.contains { $0 > 0x7F } ? "\(value)" : "")" }
}
