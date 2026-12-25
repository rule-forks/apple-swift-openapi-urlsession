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

extension URLRequest {
    init(
        _ request: HTTPRequest,
        baseURL: URL,
        requestOverrides: URLSessionTransport.Configuration.RequestOverrides? = nil
    ) throws(URLSessionTransportError) {
        guard var address = URLComponents(string: baseURL.absoluteString),
            let target = URLComponents(string: request.path ?? "")
        else {
            throw URLSessionTransportError.invalidRequestURL(
                path: request.path ?? "<nil>",
                method: request.method,
                baseURL: baseURL
            )
        }
        let path = target.percentEncodedPath
        address.percentEncodedPath += path
        address.percentEncodedQuery = target.percentEncodedQuery
        guard let url = address.url else {
            throw URLSessionTransportError.invalidRequestURL(path: path, method: request.method, baseURL: baseURL)
        }
        self.init(url: url)
        httpMethod = request.method.rawValue
        var combined: [HTTPField.Name: String] = [:]
        for field in request.headerFields {
            let separator = field.name == .cookie ? "; " : ", "
            combined[field.name] = combined[field.name].map { $0 + separator + field.isoLatin1Value } ?? field.isoLatin1Value
        }
        allHTTPHeaderFields = Dictionary(uniqueKeysWithValues: combined.map { ($0.key.rawName, $0.value) })
        #if canImport(Darwin)
            if let assumesHTTP3Capable = requestOverrides?.assumesHTTP3Capable {
                self.assumesHTTP3Capable = assumesHTTP3Capable
            }
        #endif
    }
}
