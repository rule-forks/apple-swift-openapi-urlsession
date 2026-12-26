#if canImport(Darwin)
    import Byte
    import HTTP
    import HTTP_Client

    extension Exchange.Answer {
        struct AsyncIterator: AsyncIteratorProtocol {
            var reader: HTTP.Client.Reader

            let failure: Exchange.Failure
        }
    }

    extension Exchange.Answer.AsyncIterator {
        mutating func next() async throws -> ArraySlice<UInt8>? {
            guard !Task.isCancelled else { return nil }
            do throws(HTTP.Client.Error) {
                return try await reader.next(isolation: #isolation).map { [UInt8](bitPatterns: $0)[...] }
            } catch {
                throw failure.first ?? error
            }
        }
    }
#endif
