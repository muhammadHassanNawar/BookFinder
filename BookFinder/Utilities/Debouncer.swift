//
//  Debouncer.swift
//  BookFinder
//

import Foundation

protocol Debouncing: AnyObject {
    /// Runs `action` once things have been quiet for a while. Replaces any action still waiting.
    func schedule(_ action: @escaping () -> Void)
    func cancel()
}

final class Debouncer: Debouncing {
    private let delay: TimeInterval
    private let queue: DispatchQueue
    private var pendingAction: DispatchWorkItem?

    init(delay: TimeInterval, queue: DispatchQueue = .main) {
        self.delay = delay
        self.queue = queue
    }

    deinit {
        cancel()
    }

    func schedule(_ action: @escaping () -> Void) {
        cancel()
        let item = DispatchWorkItem(block: action)
        pendingAction = item
        queue.asyncAfter(deadline: .now() + delay, execute: item)
    }

    func cancel() {
        pendingAction?.cancel()
        pendingAction = nil
    }
}
