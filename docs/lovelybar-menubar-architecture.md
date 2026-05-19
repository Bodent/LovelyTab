# LovelyBar Menu Bar Architecture

Date: 2026-05-16
Target: macOS Tahoe and later
Distribution: direct distribution with Developer ID + notarization

## Recommendation

LovelyBar should ship in two clearly separated layers:

1. A public-API core that manages LovelyBar-owned menu bar items only.
2. An optional advanced compatibility layer for cross-app inspection or control, if we decide to go beyond Apple-supported patterns later.

For v1, the public-API core is the safe path.

## What Apple Supports Well

- A menu bar utility can own one or more `NSStatusItem` instances in the system status bar.
- A status item can be shown or hidden by setting `isVisible`.
- Status item visibility persists automatically when `autosaveName` is set.
- Status items can allow user removal with `NSStatusItem.Behavior.removalAllowed`.
- Menu bar extras should stay concise, avoid depending on fixed placement, and avoid being the only path to core functionality.
- For direct distribution, Developer ID signing is required and notarization is strongly recommended.

## What Apple Does Not Expose As A Clean Public Pattern

- Public APIs do not provide a supported way to hide, collapse, or reorder other apps' menu bar extras on the user's behalf.
- Apple explicitly says not to rely on the presence or location of menu bar extras, because the system hides and shows them as space changes.
- Apple documents interactive removal for a status item, but not arbitrary drag-to-reorder behavior that an app fully controls in the system menu bar.

Inference: LovelyBar can safely implement a collapse arrow for LovelyBar-managed items, but a Bartender-style "collapse everything to the left" across other apps is not an Apple-documented public API feature.

## Best Public-API Design For LovelyBar

### 1. Model LovelyBar As A Cluster Of Owned Status Items

Use AppKit `NSStatusItem`, not only SwiftUI `MenuBarExtra`, for the cluster behavior.

- Create the arrow item first.
- Create LovelyBar-managed icon items after it.
- Because the system status bar grows from right to left as items are added, later items appear to the left of earlier ones.

This gives us:

- a persistent arrow on the right edge of the LovelyBar cluster
- LovelyBar icons to the left of the arrow
- a simple collapse action by toggling those items' `isVisible`

### 2. Collapse Only LovelyBar-Owned Items

When collapsed:

- keep the arrow item visible
- hide managed icon items with `isVisible = false`

When expanded:

- restore the managed items
- preserve the saved order from preferences

### 3. Support Reordering Through LovelyBar State, Not System Guesswork

Persist a user-defined item order in app preferences, then rebuild or refresh the `NSStatusItem` instances in that order.

Recommended v1 interaction:

- let users reorder items in a settings window or a custom management panel
- do not promise direct drag-reorder inside the macOS system menu bar itself unless we prove it is stable and supportable

This is the most Apple-aligned version of "draggable items."

### 4. Keep A Real App Surface

Do not make the arrow menu the only control surface.

Provide:

- a settings window
- a management UI for item visibility and order
- an onboarding screen for any special permissions

This matches Apple's guidance to avoid relying on menu bar extras as the sole interaction path.

## If We Want To Manage Other Apps' Menu Bar Items Later

That becomes a different product tier.

Likely ingredients:

- Accessibility trust via `AXIsProcessTrustedWithOptions`
- system-wide accessibility traversal with `AXUIElementCreateSystemWide`
- custom heuristics for discovering menu bar extras and mapping them to positions

Risks:

- fragile across macOS releases
- more permission friction
- harder QA matrix
- weaker alignment with Apple's documented menu bar guidance

If we go here, we should label it as an advanced compatibility mode instead of the core architecture.

## Direct Distribution Notes

For outside-the-App-Store distribution:

- use Developer ID signing
- notarize every shipped build
- test on the latest macOS Tahoe release before shipping

Apple's distribution guidance says:

- outside the Mac App Store, app sandboxing is recommended, not required
- Gatekeeper checks Developer ID
- notarization increases user trust and install safety

Because LovelyBar may eventually need cross-app accessibility access, direct distribution is a sensible fit. We should still validate early whether sandboxing helps or blocks the feature set we want.

## Suggested App Structure

- `App/LovelyBarApp.swift`
- `App/AppDelegate.swift`
- `Services/StatusItemClusterController.swift`
- `Services/StatusItemModelStore.swift`
- `Views/Settings/StatusItemArrangementView.swift`
- `Views/Settings/PermissionsView.swift`
- `Models/ManagedStatusItem.swift`
- `Support/PreferencesKeys.swift`

## Suggested v1 Milestones

1. Build a single-arrow + multi-item `NSStatusItem` prototype.
2. Persist collapse state and item order.
3. Add settings UI for reorder and visibility.
4. Add direct-distribution signing + notarization workflow.
5. Decide whether cross-app accessibility control is in scope for v2.

## Apple References

- Human Interface Guidelines, "The menu bar"
  - https://developer.apple.com/design/human-interface-guidelines/the-menu-bar
- `NSStatusBar`
  - https://developer.apple.com/documentation/appkit/nsstatusbar
- `NSStatusItem`
  - https://developer.apple.com/documentation/appkit/nsstatusitem
- `NSStatusItem.isVisible`
  - https://developer.apple.com/documentation/appkit/nsstatusitem/isvisible
- `NSStatusItem.autosaveName`
  - https://developer.apple.com/documentation/appkit/nsstatusitem/autosavename-swift.property
- `NSStatusItem.Behavior.removalAllowed`
  - https://developer.apple.com/documentation/appkit/nsstatusitem/behavior-swift.struct/removalallowed
- `MenuBarExtra`
  - https://developer.apple.com/documentation/swiftui/menubarextra
- `AXIsProcessTrustedWithOptions`
  - https://developer.apple.com/documentation/applicationservices/1459186-axisprocesstrustedwithoptions
- `AXUIElementCreateSystemWide`
  - https://developer.apple.com/documentation/applicationservices/1462095-axuielementcreatesystemwide
- Distributing software on macOS
  - https://developer.apple.com/macos/distribution/
- Notarizing macOS software before distribution
  - https://developer.apple.com/documentation/security/notarizing-macos-software-before-distribution
