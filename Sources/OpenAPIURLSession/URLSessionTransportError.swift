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

import Foundation
import HTTPTypes

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

enum URLSessionTransportError: Swift.Error {
    case invalidRequestURL(path: String, method: HTTPRequest.Method, baseURL: URL)
    case notHTTPResponse
    case invalidResponseStatusCode(Int)
    case streamingNotSupported
}

extension URLSessionTransportError: LocalizedError {
    var errorDescription: String? { description }
}

extension URLSessionTransportError: CustomStringConvertible {
    var description: String {
        switch self {
        case .invalidRequestURL(let path, let method, let baseURL):
            "Invalid request URL from request path: \(path), method: \(method), relative to base URL: \(baseURL.absoluteString)"

        case .notHTTPResponse:
            #if canImport(Darwin)
                "Received a non-HTTP response, of type: NSURLResponse"
            #else
                "Received a non-HTTP response, of type: URLResponse"
            #endif

        case .invalidResponseStatusCode(let code):
            "Received an HTTP response with invalid status code: \(code))"

        case .streamingNotSupported:
            "Streaming is not supported on this platform"
        }
    }
}
