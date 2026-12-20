import SwiftUI

@available(macOS 15.0, *)
public struct AppaModuleTab: TabContent {
    private let module: AnyAppaModule

    public init(module: AnyAppaModule) {
        self.module = module
    }

    public var body: some TabContent<ObjectIdentifier> {
        Tab(
            module.title,
            systemImage: module.symbol,
            value: module.id
        ) {
            module.makeView()
        }
    }
}


@MainActor
public struct AnyAppaModule: Identifiable {
    public let id: ObjectIdentifier
    let title: String
    let symbol: String
    let makeView: @MainActor () -> AnyView

    public init<Module: AppaModule>(_ type: Module.Type) {
        id = ObjectIdentifier(type)
        title = type.title
        symbol = type.symbol

        makeView = {
            AnyView(AppaModuleView<Module>())
        }
    }
}


private struct AppaModuleView<Module: AppaModule>: View {
    @State private var module: Module?

    var body: some View {
        Group {
            if let module {
                module.rootView()
            } else {
                ProgressView()
            }
        }
        .task {
            if module == nil {
                module = Module()
            }
        }
    }
}
