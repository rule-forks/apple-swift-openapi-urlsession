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

import Byte
import Foundation
import HTTP
import HTTPTypes
import HTTP_Client
import IETF_RFC_9110
import OpenAPIRuntime

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

extension URLSession {
    @concurrent func bufferedRequest(
        for request: HTTPRequest,
        baseURL: URL,
        requestBody: HTTPBody?,
        requestOverrides: URLSessionTransport.Configuration.RequestOverrides? = nil
    ) async throws -> (HTTPResponse, HTTPBody?) {
        try Task.checkCancellation()
        var urlRequest = try URLRequest(request, baseURL: baseURL, requestOverrides: requestOverrides)
        if let requestBody { urlRequest.httpBody = try await Data(collecting: requestBody, upTo: .max) }
        try Task.checkCancellation()

        let exchange = Exchange(urlRequest, over: self)
        do {
            let response = try await exchange.streaming.send(exchange.message(holding: [Byte]?.none))
            guard let body = response.content else { return (try HTTPResponse(response), nil) }
            var content: [UInt8] = []
            for try await piece in body { content.append(contentsOf: piece.lazy.map(\.bitPattern)) }
            return (
                try HTTPResponse(response),
                HTTPBody(content, length: HTTPBody.Length(body.length), iterationBehavior: .multiple)
            )
        } catch let error as HTTP.Client.Error {
            throw exchange.cause(of: error)
        }
    }
}

#if canImport(Darwin)
    extension URLSession {
        @concurrent func bidirectionalStreamingRequest(
            for request: HTTPRequest,
            baseURL: URL,
            requestBody: HTTPBody?,
            requestStreamBufferSize _: Int,
            responseStreamWatermarks _: (low: Int, high: Int),
            requestOverrides: URLSessionTransport.Configuration.RequestOverrides? = nil
        ) async throws -> (HTTPResponse, HTTPBody?) {
            let urlRequest = try URLRequest(request, baseURL: baseURL, requestOverrides: requestOverrides)
            try Task.checkCancellation()
            let exchange = Exchange(urlRequest, over: self)
            do {
                let response =
                    if let requestBody {
                        try await exchange.streaming.upload(exchange.message(holding: exchange.body(requestBody)))
                    } else {
                        try await exchange.streaming.send(exchange.message(holding: [Byte]?.none))
                    }
                let body = response.content.map {
                    HTTPBody(Exchange.Answer($0, of: exchange), length: HTTPBody.Length($0.length), iterationBehavior: .single)
                }
                try Task.checkCancellation()
                return (try HTTPResponse(response), body)
            } catch let error as HTTP.Client.Error {
                throw exchange.cause(of: error)
            }
        }
    }
#endif
