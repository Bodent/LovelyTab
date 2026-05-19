import AppKit
import os
import SwiftUI

@MainActor
final class PreferencesWindowController: NSWindowController, NSWindowDelegate {
  private let defaultContentSize = NSSize(width: 560, height: 640)
  private let logger = Logger(subsystem: "com.lovelybar.app", category: "PreferencesWindow")

  init(model: AppModel) {
    let rootView = SettingsRootView(model: model)
    let hostingController = NSHostingController(rootView: rootView)

    // LovelyBar is an LSUIElement menu-bar utility, so the preferences UI is
    // opened from our MenuBarExtra instead of a standard SwiftUI Settings scene.
    let window = NSWindow(
      contentRect: NSRect(origin: .zero, size: defaultContentSize),
      styleMask: [.titled, .closable, .miniaturizable],
      backing: .buffered,
      defer: false
    )

    window.title = "LovelyBar Settings"
    window.identifier = NSUserInterfaceItemIdentifier("lovelybar.settings")
    window.contentViewController = hostingController
    window.setContentSize(defaultContentSize)
    window.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
    window.center()
    window.isReleasedWhenClosed = false
    window.isRestorable = false
    window.tabbingMode = .disallowed

    super.init(window: window)

    shouldCascadeWindows = false
    window.delegate = self
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    nil
  }

  func present() {
    guard let window else { return }

    logger.debug(
      "Preparing preferences window. visible=\(window.isVisible, privacy: .public) key=\(window.isKeyWindow, privacy: .public) miniaturized=\(window.isMiniaturized, privacy: .public)"
    )

    NSApp.unhide(nil)
    NSApp.activate(ignoringOtherApps: true)
    normalizeWindowFrame(window)

    showWindow(nil)
    window.deminiaturize(nil)
    window.makeKeyAndOrderFront(nil)

    DispatchQueue.main.async { [weak self, weak window] in
      guard let self, let window else { return }
      self.logger.debug(
        "Presented preferences window. visible=\(window.isVisible, privacy: .public) key=\(window.isKeyWindow, privacy: .public) main=\(window.isMainWindow, privacy: .public) frame=\(window.frame.debugDescription, privacy: .public)"
      )
    }
  }

  func windowWillClose(_ notification: Notification) {
    logger.debug("Preferences window will close")
  }

  func windowDidBecomeKey(_ notification: Notification) {
    logger.debug("Preferences window became key")
  }

  private func normalizeWindowFrame(_ window: NSWindow) {
    if window.frame.size.width < 200 || window.frame.size.height < 200 {
      window.setContentSize(defaultContentSize)
    }

    let screens = NSScreen.screens
    let isOnScreen = screens.contains { $0.visibleFrame.intersects(window.frame) }

    guard !window.isVisible || !isOnScreen else {
      return
    }

    let targetScreen = window.screen ?? NSScreen.main ?? screens.first
    guard let targetScreen else { return }

    let visibleFrame = targetScreen.visibleFrame
    let origin = NSPoint(
      x: visibleFrame.midX - (defaultContentSize.width / 2),
      y: visibleFrame.midY - (defaultContentSize.height / 2)
    )

    let centeredFrame = NSRect(origin: origin, size: defaultContentSize)
    window.setFrame(centeredFrame, display: false)
    logger.debug("Recentered preferences window onto active screen")
  }
}
