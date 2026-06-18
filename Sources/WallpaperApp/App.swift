import SwiftUI
import AppKit

@main
struct WallpaperApp: App {
    @StateObject private var service = WallpaperService()
    @StateObject private var locale = LocaleManager()

    var body: some Scene {
        MenuBarExtra(locale.tr("Wallpaper")) {
            Button(locale.tr("Wallpaper Settings…")) { openSettings() }
            Divider()
            if service.isVideoPlaying {
                Button(locale.tr("Stop Video Wallpaper")) { service.stopVideo() }
            }
            if service.currentImageURL != nil || service.isVideoPlaying {
                Button(locale.tr("Restore Default")) { service.restoreDefault() }
            }
            Button(locale.tr("Quit")) {
                service.cleanup()
                NSApp.terminate(nil)
            }
        }
    }

    private func openSettings() {
        NSApp.activate(ignoringOtherApps: true)
        if let existing = NSApp.windows.first(where: { $0.title == "Wallpaper Settings" }) {
            existing.makeKeyAndOrderFront(nil)
            return
        }
        let hosting = NSHostingController(rootView: SettingsView(service: service, locale: locale))
        let window = NSWindow(contentViewController: hosting)
        window.title = "Wallpaper Settings"
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.setContentSize(NSSize(width: 440, height: 360))
        window.center()
        window.makeKeyAndOrderFront(nil)
    }
}
