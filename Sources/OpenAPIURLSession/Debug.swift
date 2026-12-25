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
import Lock

// SAFETY: a lock, because synchronous code reads the flag from any thread.
private let enabled = Lock(false)

var debugLoggingEnabled: Bool {
    get { enabled.withLock { $0 } }
    set { enabled.withLock { $0 = newValue } }
}

func debug(
    _ message: @autoclosure () -> String,
    function: String = #function,
    file: String = #file,
    line: UInt = #line
) {
    assert(
        {
            guard debugLoggingEnabled else { return true }
            let name = file.split(separator: "/").last ?? ""
            FileHandle.standardError.write(Data("[\(function) \(name):\(line)] \(message())\n".utf8))
            return true
        }()
    )
}
