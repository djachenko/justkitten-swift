import SwiftUI

@MainActor
public protocol AppaModule {
    associatedtype Root: View

    static var title: String { get }
    static var symbol: String { get }

    init()

    func rootView() -> Root
}
