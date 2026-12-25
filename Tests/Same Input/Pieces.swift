struct Pieces: AsyncSequence, Sendable {
    typealias Element = ArraySlice<UInt8>

    let pieces: [[UInt8]]

    struct AsyncIterator: AsyncIteratorProtocol {
        var rest: ArraySlice<[UInt8]>

        mutating func next() async throws -> ArraySlice<UInt8>? { rest.popFirst()?[...] }
    }

    func makeAsyncIterator() -> AsyncIterator { AsyncIterator(rest: pieces[...]) }
}
