import AppKit
import os

@MainActor
final class StatusItemClusterController: NSObject {
  private let logger = Logger(subsystem: "com.lovelybar.app", category: "StatusItemCluster")
  private let statusBar: NSStatusBar
  private let onActivateAction: (ManagedStatusAction) -> Void

  private var managedItems: [String: NSStatusItem] = [:]
  private var definitionsByID: [String: ManagedStatusDefinition] = [:]
  private var orderedIDs: [String] = []
  private var visibleItemIDs: Set<String> = []
  private var isCollapsed = false
  private var needsManagedItemRebuild = false
  private var hasScheduledApply = false

  init(
    statusBar: NSStatusBar = .system,
    onActivateAction: @escaping (ManagedStatusAction) -> Void
  ) {
    self.statusBar = statusBar
    self.onActivateAction = onActivateAction
    super.init()
  }

  func configure(with definitions: [ManagedStatusDefinition]) {
    definitionsByID = Dictionary(uniqueKeysWithValues: definitions.map { ($0.id, $0) })
    orderedIDs = definitions.map(\.id)
    needsManagedItemRebuild = true
    logger.debug("Configured cluster with \(definitions.count) managed items")
    scheduleApply()
  }

  func setCollapsed(_ collapsed: Bool) {
    isCollapsed = collapsed
    logger.debug("Requested collapsed state change: \(collapsed, privacy: .public)")
    scheduleApply()
  }

  func setVisibleItemIDs(_ ids: Set<String>) {
    visibleItemIDs = ids
    logger.debug("Requested visibility update for \(ids.count) items")
    scheduleApply()
  }

  func updateOrder(_ definitions: [ManagedStatusDefinition]) {
    definitionsByID = Dictionary(uniqueKeysWithValues: definitions.map { ($0.id, $0) })
    orderedIDs = definitions.map(\.id)
    needsManagedItemRebuild = true
    logger.debug("Requested order update")
    scheduleApply()
  }

  private func scheduleApply() {
    guard !hasScheduledApply else { return }

    hasScheduledApply = true
    logger.debug("Scheduling deferred status-item apply")

    DispatchQueue.main.async { [weak self] in
      self?.applyPendingState()
    }
  }

  private func applyPendingState() {
    hasScheduledApply = false
    logger.debug("Applying deferred status-item state")

    if needsManagedItemRebuild {
      rebuildManagedItems()
      needsManagedItemRebuild = false
    }

    updateManagedVisibility()
  }

  private func rebuildManagedItems() {
    logger.debug("Rebuilding managed status items")

    for item in managedItems.values {
      statusBar.removeStatusItem(item)
    }
    managedItems.removeAll()

    for id in orderedIDs {
      guard let definition = definitionsByID[id] else { continue }

      let item = statusBar.statusItem(withLength: NSStatusItem.squareLength)

      if let button = item.button {
        let image = NSImage(
          systemSymbolName: definition.symbolName,
          accessibilityDescription: definition.tooltip
        )
        image?.isTemplate = true
        button.image = image
        button.imagePosition = .imageOnly
        button.toolTip = definition.tooltip
        button.target = self
        button.action = #selector(handleManagedItemPress(_:))
        button.identifier = NSUserInterfaceItemIdentifier(definition.id)
      }

      managedItems[definition.id] = item
    }
  }

  private func updateManagedVisibility() {
    for (id, item) in managedItems {
      item.isVisible = !isCollapsed && visibleItemIDs.contains(id)
      logger.debug(
        "Set visibility for \(id, privacy: .public) to \(item.isVisible, privacy: .public)"
      )
    }
  }

  @objc
  private func handleManagedItemPress(_ sender: NSStatusBarButton) {
    guard
      let id = sender.identifier?.rawValue,
      let definition = definitionsByID[id]
    else {
      return
    }

    logger.debug("Activated managed status item \(id, privacy: .public)")
    onActivateAction(definition.action)
  }
}
