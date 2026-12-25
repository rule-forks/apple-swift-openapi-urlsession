enum Text {
    static func path(_ random: inout Random) -> String {
        let parts = (0..<random.number(0...3)).map { _ in
            random.pick(["a", "hello", "hello%20world", "%E2%9C%8A", "a+b", "a:b", "a;b=1", "~x", "%2F", "", ".", "..", "50%", "a b", "é", "[x]"])
        }
        let query = random.chance(40) ? random.pick(["?", "?a=1", "?a=1&b=%20", "?q=a+b", "?x=?", "?x=/y", "?é=1", "?a=[1]"]) : ""
        let fragment = random.chance(5) ? "#end" : ""
        return (random.chance(95) ? "/" : "") + parts.joined(separator: "/") + query + fragment
    }

    static func value(_ random: inout Random) -> [UInt8] {
        switch random.number(1...10) {
        case 1: []
        case 2: Array("😀 é".utf8)
        case 3: [0x61, 0xE9, 0xFF, 0x62]
        case 4: Array("a=1; b=2".utf8)
        case 5: Array("a, b,, c".utf8)
        case 6: Array("text/plain; charset=utf-8".utf8)
        case 7: Array(" padded\t".utf8)
        case 8: Array(String(repeating: "x", count: random.number(1...400)).utf8)
        default: (0..<random.number(1...12)).map { _ in UInt8(random.number(0x21...0x7E)) }
        }
    }

    static func digest(_ bytes: [UInt8]) -> String {
        String(bytes.reduce(0xCBF2_9CE4_8422_2325 as UInt64) { ($0 ^ UInt64($1)) &* 0x100_0000_01B3 }, radix: 16)
    }
}
