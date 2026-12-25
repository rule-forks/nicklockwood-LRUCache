Same(
    make: Row.init,
    show: \.text,
    causes: Row.causes,
    operations: [
        ("read the cache after each step", { $0.observed() }),
        ("set, read and remove on 8 entries", { $0.load(8) }),
        ("set, read and remove on 128 entries", { $0.load(128) }),
        ("set, read and remove on 2048 entries", { $0.load(2048) }),
    ]
).run()
