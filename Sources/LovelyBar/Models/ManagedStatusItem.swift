import Foundation

enum ManagedStatusAction: String, Codable, Hashable, Sendable {
  case showOverview
  case showPulse
  case showPinnedItems
  case openSettings
}

struct ManagedStatusDefinition: Identifiable, Hashable, Sendable {
  let id: String
  let symbolName: String
  let title: String
  let tooltip: String
  let isEnabledByDefault: Bool
  let action: ManagedStatusAction
}
