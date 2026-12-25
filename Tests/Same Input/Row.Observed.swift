import LRUCache

extension Row {
    /// Every answer of the cache after each call: `keys` and `values` have no stated order and are sorted.
    func observed() -> String {
        let released = Released()
        var lines = [String]()
        var cache: LRUCache<Int, Held>? = LRUCache<Int, Held>(
            totalCostLimit: costLimit ?? .max,
            countLimit: countLimit ?? .max,
            clearsOnMemoryPressure: clearsOnMemoryPressure
        )
        for (number, step) in steps.enumerated() {
            guard let cache else { break }
            var answer = ""
            switch step {
            case .set(let key, let cost): cache.setValue(Held("\(key)@\(number)", released), forKey: key, cost: cost)
            case .setNil(let key): cache.setValue(nil, forKey: key)
            case .read(let key): answer = cache.value(forKey: key)?.name ?? "nil"
            case .has(let key): answer = "\(cache.hasValue(forKey: key))"
            case .remove(let key): answer = cache.removeValue(forKey: key)?.name ?? "nil"
            case .countLimit(let limit): cache.countLimit = limit
            case .costLimit(let limit): cache.totalCostLimit = limit
            case .clear: cache.removeAll()
            }
            let order = cache.orderedKeys.map { "\($0)" }.joined(separator: ",")
            let held = cache.orderedValues.map(\.name).joined(separator: ",")
            let keys = cache.keys.sorted().map { "\($0)" }.joined(separator: ",")
            let values = cache.values.map(\.name).sorted().joined(separator: ",")
            let counts = "count \(cache.count) of \(cache.countLimit), cost \(cache.totalCost) of \(cache.totalCostLimit)"
            lines.append("\(step.text): \(answer); \(counts), empty \(cache.isEmpty); \(order); \(held); \(keys); \(values); went \(released.taken())")
        }
        cache = nil
        lines.append("end: went \(released.taken())")
        return lines.joined(separator: "\n")
    }
}
