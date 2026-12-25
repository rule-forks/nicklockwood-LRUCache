/// One call on the cache.
enum Step {
    case set(Int, cost: Int)
    case setNil(Int)
    case read(Int)
    case has(Int)
    case remove(Int)
    case countLimit(Int)
    case costLimit(Int)
    case clear

    /// A cost or a limit: zero, small, negative, or large. `huge` allows costs whose sum leaves `Int`.
    static func amount(_ random: inout Random, huge: Bool) -> Int {
        switch random.number(0...19) {
        case 0...4: 0
        case 5...13: random.number(1...5)
        case 14: random.number(6...40)
        case 15: -random.number(1...5)
        case 16: random.number(1_000_000...2_000_000_000)
        case 17: huge ? random.pick([Int.max, Int.max - 1, Int.max / 2, Int.max / 2 + 1, Int.min, Int.min + 1]) : 1
        case 18: huge ? random.pick([1 << 62, -(1 << 62), Int.max / 3]) : 2
        default: 1
        }
    }

    static func limit(_ random: inout Random) -> Int {
        switch random.number(0...9) {
        case 0: 0
        case 1: -random.number(1...3)
        case 2: Int.max
        case 3: random.number(1_000_000...2_000_000_000)
        default: random.number(1...12)
        }
    }

    init(_ random: inout Random, keys: Int, huge: Bool) {
        let key = random.number(0...(keys - 1))
        switch random.number(0...99) {
        case 0..<45: self = .set(key, cost: Self.amount(&random, huge: huge))
        case 45..<50: self = .setNil(key)
        case 50..<68: self = .read(key)
        case 68..<73: self = .has(key)
        case 73..<85: self = .remove(key)
        case 85..<91: self = .countLimit(Self.limit(&random))
        case 91..<97: self = .costLimit(Self.limit(&random))
        default: self = .clear
        }
    }

    var text: String {
        switch self {
        case .set(let key, let cost): "set \(key) cost \(cost)"
        case .setNil(let key): "set \(key) nil"
        case .read(let key): "read \(key)"
        case .has(let key): "has \(key)"
        case .remove(let key): "remove \(key)"
        case .countLimit(let limit): "countLimit \(limit)"
        case .costLimit(let limit): "totalCostLimit \(limit)"
        case .clear: "removeAll"
        }
    }
}
