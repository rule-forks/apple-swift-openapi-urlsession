#if canImport(Darwin)
    import Byte
    import HTTP
    import HTTP_Client

    extension Exchange {
        struct Answer: AsyncSequence, Sendable {
            let body: HTTP.Client.Body

            let failure: Failure

            init(_ body: HTTP.Client.Body, of exchange: Exchange) {
                self.body = body
                self.failure = exchange.failure
            }
        }
    }

    extension Exchange.Answer {

        func makeAsyncIterator() -> AsyncIterator {
            AsyncIterator(reader: body.makeAsyncIterator(), failure: failure)
        }
    }
#endif
