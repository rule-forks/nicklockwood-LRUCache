public import Cache
public import Cardinal

extension LRUCache {
    @usableFromInline
    struct State {
        @usableFromInline
        var recent = __CacheRecent<Key, Value>()
        @usableFromInline
        var totalCostLimit: Int
        @usableFromInline
        var countLimit: Int

        @inlinable
        init(totalCostLimit: Int, countLimit: Int) {
            self.totalCostLimit = totalCostLimit
            self.countLimit = countLimit
        }
    }
}

extension LRUCache.State {
    @inlinable
    mutating func clean() {
        recent.limit = .init(count: Cardinal(UInt(max(0, countLimit))), cost: .init(totalCostLimit))
    }

    @inlinable
    mutating func remove(_ key: Key) -> Value? {
        recent.limit = .init()
        return recent.removeValue(forKey: key)
    }
}
