Same(
    make: Call.init,
    show: \.text,
    causes: [
        (
            "a redirect that keeps the method",
            { call in
                guard call.body != nil else { return call }
                var call = call
                call.answers.removeAll { $0.keeps(call.method) }
                return call
            }
        )
    ],
    operations: [
        ("send whole", { try $0.sent(.buffered) }),
        ("send in the platform's way", { try $0.sent(.platformDefault) }),
    ]
).run()
