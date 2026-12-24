internal import Cache
internal import Cardinal

extension LRUCache {
    struct State {
        var recent = __CacheRecent<Key, Value>()
        var totalCostLimit: Int
        var countLimit: Int
    }
}

extension LRUCache.State {
    mutating func clean() {
        recent.limit = .init(count: Cardinal(UInt(max(0, countLimit))), cost: .init(totalCostLimit))
    }

    mutating func remove(_ key: Key) -> Value? {
        recent.limit = .init()
        return recent.removeValue(forKey: key)
    }
}
