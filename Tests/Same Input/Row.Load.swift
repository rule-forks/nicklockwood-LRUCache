import LRUCache

extension Row {
    /// The row on a cache of `size` entries, with the cache read only at the end: the load that the speed is measured by.
    /// Costs are taken small, and limits in proportion to the size.
    func load(_ size: Int) -> String {
        let cache = LRUCache<Int, Int>(countLimit: size, clearsOnMemoryPressure: clearsOnMemoryPressure)
        for key in 0..<size { cache.setValue(key, forKey: key, cost: key % 7) }
        var found = 0
        for number in 0..<(2 * size + steps.count) {
            let spread = { (key: Int) in (key &* 131 &+ number &* 13) % (2 * size) }
            switch steps[number % steps.count] {
            case .set(let key, let cost): cache.setValue(number, forKey: spread(key), cost: abs(cost % 16))
            case .setNil(let key): cache.setValue(nil, forKey: spread(key))
            case .read(let key): found &+= cache.value(forKey: spread(key)) ?? 0
            case .has(let key): found &+= cache.hasValue(forKey: spread(key)) ? 1 : 0
            case .remove(let key): found &+= cache.removeValue(forKey: spread(key)) ?? 0
            case .countLimit(let limit): cache.countLimit = size - abs(limit % 3)
            case .costLimit(let limit): cache.totalCostLimit = size * (4 + abs(limit % 4))
            case .clear: found &+= cache.count
            }
        }
        let order = cache.orderedKeys.map { "\($0)" }.joined(separator: ",")
        return "found \(found), count \(cache.count), cost \(cache.totalCost); \(order)"
    }
}
