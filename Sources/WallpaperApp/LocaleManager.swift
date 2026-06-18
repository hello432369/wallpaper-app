import SwiftUI

class LocaleManager: ObservableObject {
    @Published var language: Language = .zh {
        didSet { UserDefaults.standard.set(language.rawValue, forKey: "app_language") }
    }

    enum Language: String, CaseIterable, Identifiable {
        case zh, en
        var id: String { rawValue }
        var displayName: String {
            switch self {
            case .zh: return "中文"
            case .en: return "English"
            }
        }
        var nativeDisplayName: String {
            switch self {
            case .zh: return "中文"
            case .en: return "English"
            }
        }
    }

    init() {
        language = Language(rawValue: UserDefaults.standard.string(forKey: "app_language") ?? "zh") ?? .zh
    }

    func tr(_ key: String) -> String {
        guard language == .zh else { return key }
        return translations[key] ?? key
    }

    private let translations: [String: String] = [
        "Wallpaper": "壁纸",
        "Wallpaper Settings…": "壁纸设置…",
        "Stop Video Wallpaper": "停止视频壁纸",
        "Restore Default": "恢复默认",
        "Quit": "退出",

        "Image": "图片",
        "Video": "视频",
        "About": "关于",
        "Choose Image…": "选择图片…",
        "Choose Video…": "选择视频…",
        "Stop": "停止",
        "Scaling": "缩放模式",
        "Fill": "填充",
        "Fit": "适应",
        "Stretch": "拉伸",
        "Center": "居中",
        "Muted": "静音",
        "Volume": "音量",
        "No video playing": "没有播放视频",
        "WallpaperApp": "壁纸应用",
        "Set images or videos as your desktop wallpaper.\nVideos loop automatically.": "将图片或视频设置为桌面壁纸。\n视频将自动循环播放。",

        "Language": "语言",
        "中文": "中文",
        "English": "English",
    ]
}
