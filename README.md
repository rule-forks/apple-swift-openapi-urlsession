# swift-openapi-urlsession

A fork of [apple/swift-openapi-urlsession](https://github.com/apple/swift-openapi-urlsession) 1.4.0: its API over rule.codes' packages. Not affiliated with apple.

The original is the work of apple, under the Apache 2.0 licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-APACHE` and `NOTICE`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of Apple's [swift-openapi-urlsession](https://github.com/apple/swift-openapi-urlsession) 1.4.0, the transport that sends the calls of a client from Swift OpenAPI Generator over a `URLSession`, over rule.codes' [http-client](https://github.com/rule-codes/http-client).

Code that is written against Apple's library builds against this one when its manifest changes the lines below. The module is still `OpenAPIURLSession`, and Apple's own tests pass against it, except the two files that test its inner types.

| Apple's name | What gives it here |
|---|---|
| `URLSessionTransport.send`: one exchange over the caller's `URLSession`, whole or streamed both ways | http-client, in place of Apple's session delegate, its bridge from a body to a stream, its bounded buffer and swift-collections |
| `HTTPRequest`, `HTTPResponse`, `HTTPBody` in the API | the forks [swift-http-types](https://github.com/rule-forks/swift-http-types) and [swift-openapi-runtime](https://github.com/rule-forks/swift-openapi-runtime) |
| `Configuration`, `RequestOverrides`, `RequestMetadata`, `HTTPBodyProcessingMode` | Apple's names and defaults |
| The `URLRequest`: the path put after the base URL, repeated `Cookie` fields joined with `; `, field values as ISO Latin 1 | Apple's choices, written again here |

```swift
// Apple's package
.package(url: "https://github.com/apple/swift-openapi-urlsession", from: "1.4.0")
.product(name: "OpenAPIURLSession", package: "swift-openapi-urlsession")

// This fork
.package(url: "https://github.com/rule-forks/swift-openapi-urlsession", branch: "main")
.product(name: "OpenAPIURLSession", package: "swift-openapi-urlsession")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name stays the one Apple's manifest uses. The code of a generated client also takes the runtime and the HTTP types, and those must be the forks as well:

```swift
.package(url: "https://github.com/rule-forks/swift-openapi-runtime", branch: "main")
.product(name: "OpenAPIRuntime", package: "swift-openapi-runtime")
.package(url: "https://github.com/rule-forks/swift-http-types", branch: "main")
.product(name: "HTTPTypes", package: "swift-http-types")
```

Where another dependency still takes Apple's package, the root package also sets mirrors, and SwiftPM fetches the forks in their place. Write each address as the other dependency writes it, with `.git` where it does:

```sh
swift package config set-mirror --original https://github.com/apple/swift-openapi-urlsession --mirror https://github.com/rule-forks/swift-openapi-urlsession
swift package config set-mirror --original https://github.com/apple/swift-openapi-runtime --mirror https://github.com/rule-forks/swift-openapi-runtime
swift package config set-mirror --original https://github.com/apple/swift-http-types --mirror https://github.com/rule-forks/swift-http-types
```

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27.

## What becomes of the session's settings

The `URLSession` in the configuration is the caller's, and it is used as it is given. Its configuration holds for each call: headers, cookies, cache, proxy, TLS and timeouts. Its delegate still answers authentication challenges and decides on redirects. For the time of a call, the task has a delegate of http-client, which takes the answer's data and forwards those decisions to the session's delegate.

As in Apple's package, a call is streamed on Apple platforms unless `httpBodyProcessingMode` is `.buffered`, and is always whole on Linux and Windows.

Two things here that no public name shows. The sizes of the buffers of a streamed call are http-client's. When the body of a streamed request throws, the call ends with that error; Apple's package waits until the session's time limit ends it.

The fork's own test, `Tests/Same Input`, gives Apple's package and this one the same calls, made from a seed, against a local server: methods, paths, header fields, bodies, redirects, and answers that are whole, in chunks, cut off or missing. It compares the answer and what the server received. Its sessions keep no cache, which would carry the answer to one call into the next. `rule codes fork input` runs it.

No rule.codes package depends on this one.

## What differs from swift-openapi-urlsession 1.4.0

- input `a redirect that keeps the method` on Linux: a request with a body that is redirected with 307 or 308, or with 301 or 302 when its method is not POST, is sent again with its body. Apple's package sends it again without the body on Linux, with the same method. RFC 9110, section 15.4, lets only a change of method drop the content.
- compile `Tests/OpenAPIURLSessionTests/BufferedStreamTests/BufferedStreamTests.swift`: it tests `BufferedStream`, an internal type that is not here. http-client bounds the answer that is not read yet, and tests it.
- compile `Tests/OpenAPIURLSessionTests/URLSessionBidirectionalStreamingTests/HTTPBodyOutputStreamTests.swift` on macOS: it tests `HTTPBodyOutputStreamBridge`, an internal type that is not here. http-client writes the streamed request body, and tests it.

## Notice

The names, documentation, tests and the choices marked above as Apple's are Apple's and the SwiftOpenAPIGenerator project authors', under the Apache 2.0 licence in `LICENSE-APACHE`, with their notice in `NOTICE` and their contributors in `CONTRIBUTORS.txt`. Each file that comes from the upstream keeps its header, and a changed one says so.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the Apache 2.0 licence (`LICENSE-APACHE` and `NOTICE`).
