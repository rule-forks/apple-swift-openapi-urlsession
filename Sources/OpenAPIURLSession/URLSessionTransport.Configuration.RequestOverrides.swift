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
    public struct RequestOverrides: Sendable {
        private var _assumesHTTP3Capable: Bool?
    }
}

extension URLSessionTransport.Configuration.RequestOverrides {
    #if canImport(Darwin)
        @available(macOS 11.3, iOS 14.5, tvOS 14.5, watchOS 7.4, *)
    #else
        @available(*, unavailable, message: "This option is not supported on this platform")
    #endif
    public var assumesHTTP3Capable: Bool? {
        get { _assumesHTTP3Capable }
        set { _assumesHTTP3Capable = newValue }
    }

    public static var empty: Self { .init() }
}
