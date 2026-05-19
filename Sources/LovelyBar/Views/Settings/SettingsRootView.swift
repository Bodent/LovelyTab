import SwiftUI

struct SettingsRootView: View {
  @ObservedObject var model: AppModel

  var body: some View {
    VStack(alignment: .leading, spacing: 24) {
      headerCard
      itemArrangementCard
      statusCard
    }
    .padding(24)
    .frame(width: 560, height: 640, alignment: .topLeading)
    .background(.regularMaterial)
  }

  private var headerCard: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text(model.appName)
        .font(.largeTitle.bold())

      Text(model.compatibilitySummary)
        .font(.headline)
        .foregroundStyle(.secondary)

      Text(model.distributionSummary)
        .foregroundStyle(.secondary)

      Toggle(
        "Collapse LovelyBar managed items",
        isOn: Binding(
          get: { model.isCollapsed },
          set: { model.isCollapsed = $0 }
        )
      )
      .toggleStyle(.switch)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(20)
    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
  }

  private var itemArrangementCard: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text("Managed Items")
        .font(.title2.bold())

      Text("Drag to reorder the items LovelyBar owns. Toggle any item off to hide it when expanded.")
        .foregroundStyle(.secondary)

      List {
        ForEach(model.orderedDefinitions) { definition in
          HStack(spacing: 12) {
            Image(systemName: definition.symbolName)
              .frame(width: 18)
              .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 2) {
              Text(definition.title)

              Text(definition.tooltip)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }

            Spacer()

            Toggle(
              definition.title,
              isOn: Binding(
                get: { model.isVisible(definition) },
                set: { model.setVisibility(for: definition.id, isVisible: $0) }
              )
            )
            .labelsHidden()
            .toggleStyle(.switch)
          }
          .padding(.vertical, 4)
        }
        .onMove(perform: model.moveItems)
      }
      .listStyle(.inset)
      .frame(minHeight: 220, maxHeight: 280)
      .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(20)
    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
  }

  private var statusCard: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Text("Status")
          .font(.title2.bold())

        Spacer()

        Button("Reset") {
          model.resetDemoState()
        }
      }

      Text(model.lastActivatedDescription)
        .foregroundStyle(.secondary)
        .textSelection(.enabled)
    }
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(20)
    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
  }
}
