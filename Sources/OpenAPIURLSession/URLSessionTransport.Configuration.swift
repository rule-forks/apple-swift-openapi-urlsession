// ===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftOpenAPIGenerator open source project
//
// Copyright (c) 2023 Apple Inc. and the SwiftOpenAPIGenerator project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftOpenAPIGenerator project authors
//
// SPDX-License-Identifier: Apache-2.0
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

#if canImport(FoundationNetworking)
    public import FoundationNetworking
#else
    public import Foundation
#endif

extension URLSessionTransport {
    public struct Configuration: Sendable {

        public var session: URLSession

        public var requestOverrides: (@Sendable (_ metadata: RequestMetadata) -> RequestOverrides)?

        var implementation: Implementation

        init(
            session: URLSession = .shared,
            implementation: Implementation,
            requestOverrides: (@Sendable (_ metadata: RequestMetadata) -> RequestOverrides)? = nil
        ) {
            self.session = session
            self.requestOverrides = requestOverrides
            if case .streaming = implementation {
                precondition(Implementation.platformSupportsStreaming, "Streaming not supported on platform")
            }
            self.implementation = implementation
        }
    }
}

extension URLSessionTransport.Configuration {
    public init(session: URLSession = .shared, httpBodyProcessingMode: HTTPBodyProcessingMode = .platformDefault) {
        self.init(session: session, implementation: httpBodyProcessingMode.implementation)
    }

    public init(session: URLSession = .shared) { self.init(session: session, implementation: .platformDefault) }

    public init(
        session: URLSession = .shared,
        httpBodyProcessingMode: HTTPBodyProcessingMode = .platformDefault,
        requestOverrides: (@Sendable (_ metadata: RequestMetadata) -> RequestOverrides)? = nil
    ) {
        self.init(session: session, implementation: httpBodyProcessingMode.implementation, requestOverrides: requestOverrides)
    }
}
