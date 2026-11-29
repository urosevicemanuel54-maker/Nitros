import SwiftUI
import UIKit
import ImageIO
import Foundation

/// Reads pictures that ship in the app bundle's `Assets` folder.
/// iOS has no SVG renderer, so the web version's SVG banners are drawn as
/// SwiftUI gradients named the same (see `BannerLibrary`).
enum AssetLoader {
    static func url(_ relative: String) -> URL? {
        guard let base = Bundle.main.resourceURL else { return nil }
        let candidates = ["Assets/" + relative, relative]
        for candidate in candidates {
            let url = base.appendingPathComponent(candidate)
            if FileManager.default.fileExists(atPath: url.path) { return url }
        }
        return nil
    }

    static func image(_ relative: String) -> UIImage? {
        guard let url = url(relative) else { return nil }
        return UIImage(contentsOfFile: url.path)
    }

    static func isGIF(_ relative: String) -> Bool {
        relative.lowercased().hasSuffix(".gif")
    }
}

struct AssetImageView: View {
    let path: String

    var body: some View {
        if let ui = AssetLoader.image(path) {
            Image(uiImage: ui)
                .resizable()
                .scaledToFill()
        } else {
            LinearGradient(colors: [Palette.surface, Palette.surfaceLow],
                           startPoint: .top,
                           endPoint: .bottom)
        }
    }
}

/// Animated GIF banners, played with ImageIO frames.
struct AnimatedAssetImage: View {
    let path: String

    var body: some View {
        if AssetLoader.isGIF(path), AssetLoader.url(path) != nil {
            GIFView(path: path)
        } else {
            AssetImageView(path: path)
        }
    }
}

struct GIFView: UIViewRepresentable {
    let path: String

    func makeUIView(context: Context) -> UIImageView {
        let view = UIImageView()
        view.contentMode = .scaleAspectFill
        view.clipsToBounds = true
        view.backgroundColor = .clear
        if let animation = GIFView.animation(for: path) {
            view.animationImages = animation.frames
            view.animationDuration = animation.duration
            view.animationRepeatCount = 0
            view.startAnimating()
        } else if let image = AssetLoader.image(path) {
            view.image = image
        }
        return view
    }

    func updateUIView(_ uiView: UIImageView, context: Context) {}

    private static func animation(for path: String) -> (frames: [UIImage], duration: Double)? {
        guard let url = AssetLoader.url(path),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        let count = CGImageSourceGetCount(source)
        guard count > 1 else { return nil }
        var frames: [UIImage] = []
        var duration = 0.0
        for index in 0..<count {
            guard let image = CGImageSourceCreateImageAtIndex(source, index, nil) else { continue }
            frames.append(UIImage(cgImage: image))
            duration += delay(source: source, index: index)
        }
        guard !frames.isEmpty else { return nil }
        return (frames, max(duration, 0.1))
    }

    private static func delay(source: CGImageSource, index: Int) -> Double {
        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any],
              let gif = properties[kCGImagePropertyGIFDictionary] as? [CFString: Any] else {
            return 0.1
        }
        if let value = gif[kCGImagePropertyGIFUnclampedDelayTime] as? Double, value > 0 {
            return value
        }
        if let value = gif[kCGImagePropertyGIFDelayTime] as? Double, value > 0 {
            return value
        }
        return 0.1
    }
}

// MARK: - Banners

struct BannerAsset: Identifiable, Hashable {
    let name: String
    let file: String
    let gradients: [String]?

    var id: String { file }
    var isImage: Bool { gradients == nil }
}

enum BannerLibrary {
    private struct GradientBanner {
        let name: String
        let file: String
        let colors: [String]
    }

    private static let manifest = [
        "wing-shadow.webp",
        "moonlit-sky-6.gif",
        "surreal.gif",
    ]

    private static let gradientBanners: [GradientBanner] = [
        GradientBanner(name: "Aurora", file: "aurora.svg", colors: ["#1f4d52", "#4f9d8f", "#93e0c7"]),
        GradientBanner(name: "Sunset Dunes", file: "sunset-dunes.svg", colors: ["#5a2d3a", "#c2724a", "#f0b177"]),
        GradientBanner(name: "Neon Grid", file: "neon-grid.svg", colors: ["#241a4d", "#5b3ff0", "#b06bff"]),
        GradientBanner(name: "Sakura Dusk", file: "sakura-dusk.svg", colors: ["#3b2440", "#9c5d8c", "#f2b3cd"]),
        GradientBanner(name: "Ocean Drift", file: "ocean-drift.svg", colors: ["#123042", "#2e6f8e", "#7fd0d9"]),
        GradientBanner(name: "Embers", file: "embers.svg", colors: ["#2b1512", "#8a3222", "#e0803a"]),
        GradientBanner(name: "Mint Glow", file: "mint-glow.svg", colors: ["#12332c", "#2f8a6d", "#9be8c2"]),
    ]

    /// Every picture in the bundled `banners` folder, then the gradient
    /// stand-ins for the SVG files.
    static var all: [BannerAsset] {
        var items: [BannerAsset] = []
        for file in imageFiles {
            items.append(BannerAsset(name: prettyName(file), file: "banners/\(file)", gradients: nil))
        }
        for banner in gradientBanners {
            items.append(BannerAsset(name: banner.name, file: "banners/\(banner.file)", gradients: banner.colors))
        }
        return items
    }

    static func asset(for file: String) -> BannerAsset? {
        all.first { $0.file == file }
    }

    private static var imageFiles: [String] {
        var names = manifest
        for name in listedFiles() where !names.contains(name) {
            names.append(name)
        }
        return names.filter { AssetLoader.url("banners/\($0)") != nil }
    }

    private static func listedFiles() -> [String] {
        guard let folder = AssetLoader.url("banners"),
              let contents = try? FileManager.default.contentsOfDirectory(atPath: folder.path) else {
            return []
        }
        let allowed = ["webp", "png", "jpg", "jpeg", "gif", "avif"]
        return contents
            .filter { allowed.contains(($0 as NSString).pathExtension.lowercased()) }
            .sorted()
    }

    static func prettyName(_ file: String) -> String {
        let base = (file as NSString).deletingPathExtension.replacingOccurrences(of: "-", with: " ")
        let trimmed = base.trimmingCharacters(in: .whitespaces)
        guard let first = trimmed.first else { return "Banner" }
        return String(first).uppercased() + trimmed.dropFirst()
    }
}

/// A banner: a bundled picture, one of the SVG gradients, or a plain colour.
struct BannerArtView: View {
    let colorHex: String
    let file: String?

    var body: some View {
        ZStack {
            if let asset = file.flatMap(BannerLibrary.asset(for:)) {
                if let gradients = asset.gradients {
                    LinearGradient(colors: gradients.colorList,
                                   startPoint: .topLeading,
                                   endPoint: .bottomTrailing)
                } else {
                    AnimatedAssetImage(path: asset.file)
                }
            } else {
                LinearGradient(colors: [Color(hex: colorHex), Color(hex: colorHex).adjusted(by: -0.18)],
                               startPoint: .topLeading,
                               endPoint: .bottomTrailing)
                RadialGradient(colors: [Color.white.opacity(0.10), Color.clear],
                               center: UnitPoint(x: 0.75, y: 0.25),
                               startRadius: 2,
                               endRadius: 220)
            }
        }
    }
}
