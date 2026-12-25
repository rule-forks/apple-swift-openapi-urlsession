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

extension URLSessionTransport.Configuration {
    enum Implementation {
        case buffering
        case streaming(requestBodyStreamBufferSize: Int, responseBodyStreamWatermarks: (low: Int, high: Int))
    }
}

extension URLSessionTransport.Configuration.Implementation {
    static var platformSupportsStreaming: Bool {
        #if canImport(Darwin)
            true
        #else
            false
        #endif
    }

    static var platformDefault: Self {
        guard platformSupportsStreaming else { return .buffering }
        return .streaming(
            requestBodyStreamBufferSize: 16 * 1024,
            responseBodyStreamWatermarks: (low: 16 * 1024, high: 32 * 1024)
        )
    }
}
