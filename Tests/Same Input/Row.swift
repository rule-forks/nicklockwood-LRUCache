/// One input: the limits a cache starts with and a long row of calls on it.
struct Row {
    var countLimit: Int?
    var costLimit: Int?
    let clearsOnMemoryPressure: Bool
    var steps: [Step]

    init(_ random: inout Random) {
        countLimit = random.chance(60) ? Step.limit(&random) : nil
        costLimit = random.chance(50) ? Step.limit(&random) : nil
        clearsOnMemoryPressure = random.chance(50)
        let keys = random.pick([1, 2, 3, 5, 8, 12, 40])
        let huge = random.chance(5)
        let length = random.pick([20, 60, 150, 300])
        var steps = [Step]()
        for _ in 0..<length { steps.append(Step(&random, keys: keys, huge: huge)) }
        self.steps = steps
    }

    var text: String {
        let count = countLimit.map { "\($0)" } ?? "none"
        let cost = costLimit.map { "\($0)" } ?? "none"
        let head = "countLimit \(count), totalCostLimit \(cost), clearsOnMemoryPressure \(clearsOnMemoryPressure)"
        return ([head] + steps.map(\.text)).joined(separator: "\n")
    }
}
