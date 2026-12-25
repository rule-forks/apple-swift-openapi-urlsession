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
import HTTP
import HTTPTypes
import HTTP_Client
import HTTP_Client_Foundation_Integration
import IETF_RFC_9110

#if canImport(FoundationNetworking)
    import FoundationNetworking
#endif

extension HTTPResponse {
    init(_ urlResponse: URLResponse) throws(URLSessionTransportError) {
        let response: IETF.RFC.`9110`.Message.Response<Void>
        do throws(HTTP.Client.Error) {
            response = try .init(urlResponse, content: ())
        } catch {
            throw .notHTTPResponse
        }
        try self.init(response)
    }

    init<Content>(_ response: IETF.RFC.`9110`.Message.Response<Content>) throws(URLSessionTransportError) {
        let code = response.status.code
        guard (0...999).contains(code) else { throw .invalidResponseStatusCode(code) }
        self.init(status: .init(code: code))
        for field in response.headers {
            guard let name = HTTPField.Name(field.name.description) else { continue }
            headerFields.append(HTTPField(name: name, isoLatin1Value: field.value.text))
        }
    }
}
