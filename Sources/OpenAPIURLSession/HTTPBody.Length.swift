import Cardinal
import OpenAPIRuntime

extension HTTPBody.Length {
    init(_ length: Cardinal?) {
        self = length.map { .known(Int64(clamping: UInt($0))) } ?? .unknown
    }
}
