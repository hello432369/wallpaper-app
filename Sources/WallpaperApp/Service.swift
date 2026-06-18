import Cocoa
import AVFoundation
import AVKit

enum ImageScaling: String, CaseIterable, Identifiable {
    case fill, fit, stretch, center
    var id: String { rawValue }
}

class WallpaperService: ObservableObject {
    @Published var currentImageURL: URL?
    @Published var currentVideoURL: URL?
    @Published var isVideoPlaying = false
    @Published var scaling: ImageScaling = .fill
    @Published var isMuted = true
    @Published var videoVolume: Float = 0

    private var videoWindow: NSWindow?
    var queuePlayer: AVQueuePlayer?
    private var playerLooper: AVPlayerLooper?
    private var playerView: AVPlayerView?
    private var originalWallpaperURL: URL?

    init() {
        if let screen = NSScreen.main {
            originalWallpaperURL = NSWorkspace.shared.desktopImageURL(for: screen)
        }
        NotificationCenter.default.addObserver(
            self, selector: #selector(updateVideoFrame),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
    }

    func setImage(url: URL) throws {
        guard let screen = NSScreen.main else { throw ServiceError.noScreen }
        var opts: [NSWorkspace.DesktopImageOptionKey: Any] = [
            .imageScaling: scalingValue()
        ]
        if scaling == .fill {
            opts[NSWorkspace.DesktopImageOptionKey(rawValue: "NSWorkspaceDesktopImageAllowClippingKey")] = true
        }
        try NSWorkspace.shared.setDesktopImageURL(url, for: screen, options: opts)
        currentImageURL = url
    }

    private func scalingValue() -> Int {
        switch scaling {
        case .fill, .fit:  return 3
        case .stretch:      return 1
        case .center:       return 2
        }
    }

    func playVideo(url: URL) {
        stopVideo()

        let item = AVPlayerItem(asset: AVAsset(url: url))
        let queue = AVQueuePlayer(playerItem: item)
        queue.isMuted = isMuted
        queue.volume = videoVolume
        playerLooper = AVPlayerLooper(player: queue, templateItem: item)
        queuePlayer = queue

        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }

        let view = AVPlayerView(frame: screen.frame)
        view.player = queue
        view.controlsStyle = .none
        view.videoGravity = .resizeAspectFill
        playerView = view

        let window = NSWindow(
            contentRect: screen.frame, styleMask: [.borderless],
            backing: .buffered, defer: false)
        window.contentView = view
        window.level = .init(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) - 1)
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        window.ignoresMouseEvents = true
        window.title = ""
        window.orderFrontRegardless()
        videoWindow = window

        queue.play()
        currentVideoURL = url
        isVideoPlaying = true
    }

    func stopVideo() {
        queuePlayer?.pause()
        playerLooper?.disableLooping()
        playerLooper = nil
        queuePlayer = nil
        playerView?.player = nil
        playerView = nil
        videoWindow?.close()
        videoWindow = nil
        isVideoPlaying = false
    }

    func restoreDefault() {
        stopVideo()
        if let url = originalWallpaperURL {
            try? setImage(url: url)
        }
    }

    func cleanup() {
        stopVideo()
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func updateVideoFrame() {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }
        DispatchQueue.main.async {
            self.videoWindow?.setFrame(screen.frame, display: true)
            self.playerView?.frame = screen.frame
        }
    }

    deinit { cleanup() }
}

enum ServiceError: Error {
    case noScreen
}
