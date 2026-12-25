import Lock

extension Exchange {
    final class Failure: Sendable {
        // SAFETY: a lock, because the session's callbacks cannot await. It holds the first cause.
        private let cause = Lock<(any Swift.Error)?>(nil)
    }
}

extension Exchange.Failure {
    var first: (any Swift.Error)? { cause.withLock { $0 } }

    func record(_ error: any Swift.Error) {
        cause.withLock { $0 = $0 ?? error }
    }
}
