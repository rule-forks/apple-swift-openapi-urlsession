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

import HTTPTypes

extension HTTPField {
    init(name: Name, isoLatin1Value: String) {
        self.init(name: name, value: isoLatin1Value.unicodeScalars.map { $0.value <= 0xFF ? UInt8($0.value) : 0x20 })
    }

    var isoLatin1Value: String {
        guard !value.utf8.allSatisfy({ $0 < 0x80 }) else { return value }
        return unsafe withUnsafeBytesOfValue { octets in
            var text = ""
            unsafe text.unicodeScalars.append(contentsOf: octets.lazy.map { Unicode.Scalar($0) })
            return text
        }
    }
}
