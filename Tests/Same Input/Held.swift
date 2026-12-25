/// What went out of the cache, by the order of the calls.
final class Released {
    var names: [String] = []

    func taken() -> String {
        defer { names.removeAll() }
        return names.sorted().joined(separator: " ")
    }
}

/// A value that says when the cache lets it go.
final class Held {
    let name: String
    let released: Released

    init(_ name: String, _ released: Released) {
        self.name = name
        self.released = released
    }

    deinit { released.names.append(name) }
}
