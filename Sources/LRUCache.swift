//
//  LRUCache.swift
//  LRUCache
//
//  Created by Nick Lockwood on 05/08/2021.
//  Copyright © 2021 Nick Lockwood. All rights reserved.
//
//  Distributed under the permissive MIT license
//  Get the latest version from here:
//
//  https://github.com/nicklockwood/LRUCache
//
//  Permission is hereby granted, free of charge, to any person obtaining a copy
//  of this software and associated documentation files (the "Software"), to
//  deal in the Software without restriction, including without limitation the
//  rights to use, copy, modify, merge, publish, distribute, sublicense, and/or
//  sell copies of the Software, and to permit persons to whom the Software is
//  furnished to do so, subject to the following conditions:
//
//  The above copyright notice and this permission notice shall be included in
//  all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
//  IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
//  FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
//  AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
//  LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
//  FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS
//  IN THE SOFTWARE.
//

public import Cache
internal import Dispatch
internal import Foundation
public import Lock

public final class LRUCache<Key: Hashable & Sendable, Value> {
    // SAFETY: the public API is synchronous and callable from any thread, so no actor; no call re-enters, so not recursive.
    @usableFromInline
    let state: Lock<State>

    #if os(iOS) || os(macOS) || os(tvOS) || os(watchOS) || os(visionOS)
        private let memoryPressureSource: (any DispatchSourceMemoryPressure)?
    #endif

    public init(
        totalCostLimit: Int = .max,
        countLimit: Int = .max,
        clearsOnMemoryPressure: Bool = true
    ) {
        self.state = Lock(State(totalCostLimit: totalCostLimit, countLimit: countLimit))

        #if os(iOS) || os(macOS) || os(tvOS) || os(watchOS) || os(visionOS)
            if clearsOnMemoryPressure {
                self.memoryPressureSource =
                    DispatchSource
                    .makeMemoryPressureSource(eventMask: [.warning, .critical], queue: .global())
                memoryPressureSource?.setEventHandler { [weak self] in
                    self?.removeAll()
                }
                memoryPressureSource?.resume()
            } else {
                self.memoryPressureSource = nil
            }
        #endif
    }

    deinit {
        #if os(iOS) || os(macOS) || os(tvOS) || os(watchOS) || os(visionOS)
            self.memoryPressureSource?.cancel()
        #endif
    }
}

extension LRUCache: Sendable where Value: Sendable {}

extension LRUCache {
    @inlinable
    public var totalCost: Int {
        atomic { Int($0.recent.cost) }
    }

    @inlinable
    public var totalCostLimit: Int {
        get { atomic { $0.totalCostLimit } }
        set {
            atomic {
                $0.totalCostLimit = newValue
                $0.clean()
            }
        }
    }

    @inlinable
    public var count: Int {
        atomic { $0.recent.count }
    }

    @inlinable
    public var countLimit: Int {
        get { atomic { $0.countLimit } }
        set {
            atomic {
                $0.countLimit = newValue
                $0.clean()
            }
        }
    }

    @inlinable
    public var isEmpty: Bool {
        atomic { $0.recent.isEmpty }
    }

    @inlinable
    public var keys: some Swift.Collection<Key> {
        atomic { $0.recent.keys }
    }

    @inlinable
    public var values: some Swift.Collection<Value> {
        atomic { $0.recent.map(\.value) }
    }

    @inlinable
    public var orderedKeys: [Key] {
        atomic { $0.recent.map(\.key) }
    }

    @inlinable
    public var orderedValues: [Value] {
        atomic { $0.recent.map(\.value) }
    }

    @inlinable
    public func setValue(_ value: Value?, forKey key: Key, cost: Int = 0) {
        guard let value else {
            removeValue(forKey: key)
            return
        }
        atomic {
            $0.recent.insert(value, forKey: key, cost: .init(cost))
            $0.clean()
        }
    }

    @inlinable
    public func hasValue(forKey key: Key) -> Bool {
        atomic { $0.recent.contains(key) }
    }

    @inlinable
    public func value(forKey key: Key) -> Value? {
        atomic { $0.recent.value(forKey: key) }
    }

    @discardableResult
    @inlinable
    public func removeValue(forKey key: Key) -> Value? {
        atomic { $0.remove(key) }
    }

    @inlinable
    public func removeAll() {
        atomic { $0.recent.removeAll() }
    }
}

extension LRUCache {
    @inlinable
    func atomic<T>(_ action: (inout State) -> T) -> T {
        state.withLock { state in
            // SAFETY: a value that is not Sendable leaves the lock only in a cache that is not Sendable either.
            nonisolated(unsafe) let result = action(&state)
            return unsafe result
        }
    }
}
