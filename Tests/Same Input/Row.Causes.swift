extension Row {
    static let causes: [(name: String, without: (Row) -> Row)] = [
        ("a total cost outside Int", { $0.withCostsInsideInt() })
    ]

    /// A row whose costs, all added up without their signs, leave `Int` gets its huge costs and cost limits made smaller.
    /// Every other row stays as it is, so this cause explains no other difference.
    private func withCostsInsideInt() -> Row {
        var sum: Int128 = 0
        for case .set(_, let cost) in steps { sum += Int128(cost.magnitude) }
        guard sum > Int128(Int.max) else { return self }
        let smaller = { (amount: Int) in amount.magnitude > 1 << 40 ? amount >> 32 : amount }
        var row = self
        row.costLimit = costLimit.map(smaller)
        row.steps = steps.map { step in
            switch step {
            case .set(let key, let cost): .set(key, cost: smaller(cost))
            case .costLimit(let limit): .costLimit(smaller(limit))
            default: step
            }
        }
        return row
    }
}
