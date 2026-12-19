import Foundation

/// Swift String equality normalizes Unicode; source offsets require exact bytes.
struct MarkdownSource: Equatable, Sendable {
    let text: String
    init(_ text: String) { self.text = text }
    static func == (lhs: Self, rhs: Self) -> Bool {
        // SwiftUI compares the captured source for many lazy rows during a jump.
        // Shared storage is identical. For distinct buffers compare the original bytes.
        var left = lhs.text
        var right = rhs.text
        return left.withUTF8 { a in
            right.withUTF8 { b in
                guard a.count == b.count else { return false }
                if a.baseAddress == b.baseAddress { return true }
                return a.elementsEqual(b)
            }
        }
    }
}

/// SwiftUI owns cancellation and publication; parsing never occupies its actor.
func backgroundMarkdownAnalysis<Value: Sendable>(
    _ compute: @escaping @Sendable () -> Value
) async -> Value? {
    let worker = Task.detached(priority: .userInitiated, operation: compute)
    let result = await withTaskCancellationHandler {
        await worker.value
    } onCancel: {
        worker.cancel()
    }
    return Task.isCancelled ? nil : result
}

/// A bounded, view-owned memoization helper. The source of truth remains the
/// view's inputs; reading this cache never publishes a SwiftUI state change.
/// Keep it on the UI thread and include every derivation input in the key.
final class DerivedValueCache<Key: Equatable, Value> {
    private var entry: (key: Key, value: Value)?

    func value(for key: Key, compute: () -> Value) -> Value {
        if let entry, entry.key == key { return entry.value }
        let value = compute()
        entry = (key, value)
        return value
    }
}
