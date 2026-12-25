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

public import Foundation
public import HTTPTypes
public import OpenAPIRuntime

public struct URLSessionTransport: ClientTransport {

    public var configuration: Configuration

    public init(configuration: Configuration = .init()) { self.configuration = configuration }
}

extension URLSessionTransport {

    @concurrent public func send(
        _ request: HTTPRequest,
        body requestBody: HTTPBody?,
        baseURL: URL,
        operationID: String
    ) async throws -> (HTTPResponse, HTTPBody?) {
        let requestOverrides = configuration.requestOverrides?(.init(operationID: operationID))
        switch configuration.implementation {
        case .streaming(let requestBodyStreamBufferSize, let responseBodyStreamWatermarks):
            #if canImport(Darwin)
                return try await configuration.session.bidirectionalStreamingRequest(
                    for: request,
                    baseURL: baseURL,
                    requestBody: requestBody,
                    requestStreamBufferSize: requestBodyStreamBufferSize,
                    responseStreamWatermarks: responseBodyStreamWatermarks,
                    requestOverrides: requestOverrides
                )
            #else
                throw URLSessionTransportError.streamingNotSupported
            #endif

        case .buffering:
            return try await configuration.session.bufferedRequest(
                for: request,
                baseURL: baseURL,
                requestBody: requestBody,
                requestOverrides: requestOverrides
            )
        }
    }
}
