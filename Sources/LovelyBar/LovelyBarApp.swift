import AppKit
import os
import SwiftUI

@main
struct LovelyBarApp: App {
  @NSApplicationDelegateAdaptor(LovelyBarAppDelegate.self) private var appDelegate

  var body: some Scene {
    MenuBarExtra("LovelyBar", systemImage: "chevron.left") {
      Button("Toggle LovelyBar Items") {
        appDelegate.toggleCollapsed()
      }

      Divider()

      Button("Settings...") {
        appDelegate.openSettings()
      }
      .keyboardShortcut(",")

      Button("Quit LovelyBar") {
        appDelegate.quit()
      }
      .keyboardShortcut("q")
    }
    .menuBarExtraStyle(.menu)
  }
}

@MainActor
final class LovelyBarAppDelegate: NSObject, NSApplicationDelegate {
  private let logger = Logger(subsystem: "com.lovelybar.app", category: "AppDelegate")
  private lazy var preferencesWindowController = PreferencesWindowController(model: appModel)
  private let appModel = AppModel()

  func applicationDidFinishLaunching(_ notification: Notification) {
    logger.debug("Application did finish launching")
  }

  func toggleCollapsed() {
    logger.debug("Toggling collapsed state from menu bar extra")
    DispatchQueue.main.async { [weak self] in
      self?.appModel.isCollapsed.toggle()
    }
  }

  func openSettings() {
    logger.debug("Opening settings from menu bar extra")
    DispatchQueue.main.async { [weak self] in
      self?.preferencesWindowController.present()
    }
  }

  func quit() {
    logger.debug("Quitting LovelyBar")
    DispatchQueue.main.async {
      NSApplication.shared.terminate(nil)
    }
  }

}
