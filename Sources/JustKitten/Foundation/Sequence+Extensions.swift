//
//  Sequence+Extensions.swift
//  JustKitten
//
//  Created by justin on 12/12/26.
//


public extension Sequence {
    func min(by key: (Element) throws -> some Comparable) rethrows -> Element? {
        try self.min { try key($0) < key($1) }
    }

    func max(by key: (Element) throws -> some Comparable) rethrows -> Element? {
        try self.max { try key($0) < key($1) }
    }

    func sorted(by key: (Element) throws -> some Comparable, reverse: Bool = false) rethrows -> [Element] {
        if reverse {
            try sorted { try key($0) > key($1) }
        } else {
            try sorted { try key($0) < key($1) }
        }
    }

    func isDistinct<T: Hashable>(by key: (Element) throws -> T) rethrows -> Bool {
        var seen = Set<T>()
        return try allSatisfy { seen.insert(try key($0)).inserted }
    }
}
