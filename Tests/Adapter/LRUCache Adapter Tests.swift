import LRUCache
import Testing

@Suite struct `LRUCache Adapter Tests` {
    @Test func `removing a value of negative cost puts out nothing until the next change`() {
        let cache = LRUCache<String, Int>(totalCostLimit: 5)
        cache.setValue(1, forKey: "a", cost: -4)
        cache.setValue(2, forKey: "b", cost: 4)
        cache.setValue(3, forKey: "c", cost: 4)
        #expect(cache.removeValue(forKey: "a") == 1)
        #expect(cache.orderedKeys == ["b", "c"])
        #expect(cache.totalCost == 8)
        #expect(cache.totalCostLimit == 5)
        cache.setValue(4, forKey: "d")
        #expect(cache.orderedKeys == ["c", "d"])
    }

    @Test func `a negative count limit is kept as given and holds nothing`() {
        let cache = LRUCache<Int, Int>(countLimit: -1)
        #expect(cache.countLimit == -1)
        cache.setValue(1, forKey: 1)
        #expect(cache.isEmpty)
    }

    @Test func `values need not be Sendable`() {
        final class Held {}
        let cache = LRUCache<Int, Held>()
        let held = Held()
        cache.setValue(held, forKey: 1)
        #expect(cache.value(forKey: 1) === held)
        #expect(cache.removeValue(forKey: 1) === held)
        #expect(cache.isEmpty)
    }

    @Test func `keys and values stay as they were taken`() {
        let cache = LRUCache<Int, Int>()
        cache.setValue(10, forKey: 1)
        let keys = cache.keys
        let values = cache.values
        cache.removeAll()
        #expect(Array(keys) == [1])
        #expect(Array(values) == [10])
    }

    @Test func `a total cost outside Int puts out the least recently used value`() {
        let cache = LRUCache<String, Int>()
        cache.setValue(1, forKey: "a", cost: .max)
        cache.setValue(2, forKey: "b", cost: .max)
        #expect(cache.orderedKeys == ["b"])
        #expect(cache.totalCost == .max)
    }
}
