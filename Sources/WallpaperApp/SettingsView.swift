import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @ObservedObject var service: WallpaperService
    @ObservedObject var locale: LocaleManager
    @State private var showImagePicker = false
    @State private var showVideoPicker = false
    @State private var errorMessage: String?

    var body: some View {
        TabView {
            imageTab.tabItem { Label(locale.tr("Image"), systemImage: "photo") }
            videoTab.tabItem { Label(locale.tr("Video"), systemImage: "video") }
            aboutTab.tabItem { Label(locale.tr("About"), systemImage: "info.circle") }
        }
        .padding()
        .frame(minWidth: 440, minHeight: 360)
    }

    private var imageTab: some View {
        Form {
            HStack {
                Button(locale.tr("Choose Image…")) { showImagePicker = true }
                    .fileImporter(isPresented: $showImagePicker, allowedContentTypes: [.image]) { result in
                        if case .success(let url) = result {
                            do {
                                try service.setImage(url: url)
                                errorMessage = nil
                            } catch {
                                errorMessage = error.localizedDescription
                            }
                        }
                    }
                if service.currentImageURL != nil {
                    Button(locale.tr("Restore Default")) { service.restoreDefault() }
                }
            }

            Picker(locale.tr("Scaling"), selection: $service.scaling) {
                Text(locale.tr("Fill")).tag(ImageScaling.fill)
                Text(locale.tr("Fit")).tag(ImageScaling.fit)
                Text(locale.tr("Stretch")).tag(ImageScaling.stretch)
                Text(locale.tr("Center")).tag(ImageScaling.center)
            }
            .onChange(of: service.scaling) { _ in
                guard let url = service.currentImageURL else { return }
                try? service.setImage(url: url)
            }

            if let url = service.currentImageURL {
                Label(url.lastPathComponent, systemImage: "checkmark.circle")
                    .foregroundColor(.green)
            }
            if let msg = errorMessage {
                Text(msg).foregroundColor(.red).font(.caption)
            }
        }
    }

    private var videoTab: some View {
        Form {
            HStack {
                Button(locale.tr("Choose Video…")) { showVideoPicker = true }
                    .fileImporter(isPresented: $showVideoPicker, allowedContentTypes: [.mpeg4Movie, .quickTimeMovie, .mpeg2Video, .avi]) { result in
                        if case .success(let url) = result {
                            service.playVideo(url: url)
                        }
                    }
                if service.isVideoPlaying {
                    Button(locale.tr("Stop")) { service.stopVideo() }
                }
            }

            if service.isVideoPlaying, let url = service.currentVideoURL {
                Label(url.lastPathComponent, systemImage: "play.circle")
                    .foregroundColor(.blue)

                Toggle(locale.tr("Muted"), isOn: $service.isMuted)
                    .onChange(of: service.isMuted) { muted in
                        service.queuePlayer?.isMuted = muted
                    }

                if !service.isMuted {
                    Slider(value: $service.videoVolume, in: 0...1) {
                        Text(locale.tr("Volume"))
                    }
                    .onChange(of: service.videoVolume) { vol in
                        service.queuePlayer?.volume = vol
                    }
                }
            } else {
                Text(locale.tr("No video playing")).foregroundColor(.secondary)
            }
        }
    }

    private var aboutTab: some View {
        VStack(spacing: 12) {
            Image(systemName: "wallpaper")
                .font(.system(size: 36))
                .foregroundColor(.accentColor)
            Text(locale.tr("WallpaperApp")).font(.headline)
            Text(locale.tr("Set images or videos as your desktop wallpaper.\nVideos loop automatically."))
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .font(.caption)

            Divider()

            Picker(locale.tr("Language"), selection: $locale.language) {
                ForEach(LocaleManager.Language.allCases) { lang in
                    Text(lang.nativeDisplayName).tag(lang)
                }
            }
            .pickerStyle(.radioGroup)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
