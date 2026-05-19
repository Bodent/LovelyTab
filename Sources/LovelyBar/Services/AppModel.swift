import Foundation
import SwiftUI

@MainActor
final class AppModel: ObservableObject {
  private enum DefaultsKey {
    static let isCollapsed = "lovelybar.statusCluster.isCollapsed"
    static let orderedIDs = "lovelybar.statusCluster.orderedIDs"
    static let visibleIDs = "lovelybar.statusCluster.visibleIDs"
  }

  let appName = "LovelyBar"
  let compatibilitySummary = "Built for macOS Tahoe and later"
  let distributionSummary = "Direct distribution scaffold with menu bar ownership"

  @Published var orderedDefinitions: [ManagedStatusDefinition] {
    didSet {
      persistOrder()
      controller?.updateOrder(orderedDefinitions)
    }
  }

  @Published var visibleIDs: Set<String> {
    didSet {
      persistVisibility()
      controller?.setVisibleItemIDs(visibleIDs)
    }
  }

  @Published var isCollapsed: Bool {
    didSet {
      persistCollapsedState()
      controller?.setCollapsed(isCollapsed)
    }
  }

  @Published var lastActivatedDescription = "Use the status items to preview LovelyBar actions."

  private let defaults: UserDefaults
  private weak var controller: StatusItemClusterController?

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults

    let definitions = AppModel.defaultDefinitions
    let ordered = AppModel.restoreOrder(from: defaults, using: definitions)

    orderedDefinitions = ordered
    visibleIDs = AppModel.restoreVisibleIDs(from: defaults, using: ordered)
    isCollapsed = defaults.object(forKey: DefaultsKey.isCollapsed) as? Bool ?? false
  }

  func attach(controller: StatusItemClusterController) {
    self.controller = controller
    controller.configure(with: orderedDefinitions)
    controller.setVisibleItemIDs(visibleIDs)
    controller.setCollapsed(isCollapsed)
  }

  func handle(_ action: ManagedStatusAction) {
    switch action {
    case .showOverview:
      lastActivatedDescription = "Overview selected. This is where LovelyBar can expose a compact status dashboard."
    case .showPulse:
      lastActivatedDescription = "Pulse selected. This can become a live indicator for background activity or health."
    case .showPinnedItems:
      lastActivatedDescription = "Pinned items selected. This is the natural home for future user-managed favorite icons."
    case .openSettings:
      lastActivatedDescription = "Settings opened."
    }
  }

  func setCollapsedFromStatusBar(_ collapsed: Bool) {
    guard isCollapsed != collapsed else { return }
    isCollapsed = collapsed
  }

  func setVisibility(for id: String, isVisible: Bool) {
    if isVisible {
      visibleIDs.insert(id)
    } else {
      visibleIDs.remove(id)
    }
  }

  func moveItems(fromOffsets source: IndexSet, toOffset destination: Int) {
    orderedDefinitions.move(fromOffsets: source, toOffset: destination)
  }

  func resetDemoState() {
    orderedDefinitions = AppModel.defaultDefinitions
    visibleIDs = Set(orderedDefinitions.filter(\.isEnabledByDefault).map(\.id))
    isCollapsed = false
    lastActivatedDescription = "LovelyBar reset to its default scaffold state."
  }

  func isVisible(_ definition: ManagedStatusDefinition) -> Bool {
    visibleIDs.contains(definition.id)
  }

  private func persistCollapsedState() {
    defaults.set(isCollapsed, forKey: DefaultsKey.isCollapsed)
  }

  private func persistOrder() {
    defaults.set(orderedDefinitions.map(\.id), forKey: DefaultsKey.orderedIDs)
  }

  private func persistVisibility() {
    defaults.set(Array(visibleIDs).sorted(), forKey: DefaultsKey.visibleIDs)
  }

  private static let defaultDefinitions: [ManagedStatusDefinition] = [
    ManagedStatusDefinition(
      id: "overview",
      symbolName: "rectangle.3.group.bubble.left.fill",
      title: "Overview",
      tooltip: "Open the LovelyBar overview placeholder",
      isEnabledByDefault: true,
      action: .showOverview
    ),
    ManagedStatusDefinition(
      id: "pulse",
      symbolName: "bolt.fill",
      title: "Pulse",
      tooltip: "Show the LovelyBar pulse placeholder",
      isEnabledByDefault: true,
      action: .showPulse
    ),
    ManagedStatusDefinition(
      id: "pinned",
      symbolName: "pin.fill",
      title: "Pinned",
      tooltip: "Show the pinned items placeholder",
      isEnabledByDefault: true,
      action: .showPinnedItems
    ),
    ManagedStatusDefinition(
      id: "settings",
      symbolName: "gearshape.fill",
      title: "Settings",
      tooltip: "Open LovelyBar settings",
      isEnabledByDefault: true,
      action: .openSettings
    ),
  ]

  private static func restoreOrder(
    from defaults: UserDefaults,
    using definitions: [ManagedStatusDefinition]
  ) -> [ManagedStatusDefinition] {
    let savedIDs = defaults.stringArray(forKey: DefaultsKey.orderedIDs) ?? []
    let definitionsByID = Dictionary(uniqueKeysWithValues: definitions.map { ($0.id, $0) })

    let savedDefinitions = savedIDs.compactMap { definitionsByID[$0] }
    let missingDefinitions = definitions.filter { definition in
      !savedIDs.contains(definition.id)
    }

    return savedDefinitions + missingDefinitions
  }

  private static func restoreVisibleIDs(
    from defaults: UserDefaults,
    using definitions: [ManagedStatusDefinition]
  ) -> Set<String> {
    if let savedIDs = defaults.stringArray(forKey: DefaultsKey.visibleIDs) {
      return Set(savedIDs)
    }

    return Set(definitions.filter(\.isEnabledByDefault).map(\.id))
  }
}
