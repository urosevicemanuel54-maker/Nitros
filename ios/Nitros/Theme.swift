import SwiftUI
import UIKit
import Foundation

extension Color {
    init(hex: String) {
        var text = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("#") { text.removeFirst() }
        if text.count == 3 {
            text = text.map { "\($0)\($0)" }.joined()
        }
        var value: UInt64 = 0
        Scanner(string: text).scanHexInt64(&value)
        let red = Double((value & 0xFF0000) >> 16) / 255
        let green = Double((value & 0x00FF00) >> 8) / 255
        let blue = Double(value & 0x0000FF) / 255
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: 1)
    }

    var hexString: String {
        let ui = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        ui.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return String(format: "#%02X%02X%02X",
                      Int(round(red * 255)),
                      Int(round(green * 255)),
                      Int(round(blue * 255)))
    }

    /// Lightens or darkens the colour by `amount` (-1 ... 1).
    func adjusted(by amount: Double) -> Color {
        let ui = UIColor(self)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        ui.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        func clamped(_ value: CGFloat) -> CGFloat {
            min(max(value + CGFloat(amount), 0), 1)
        }
        return Color(.sRGB,
                     red: Double(clamped(red)),
                     green: Double(clamped(green)),
                     blue: Double(clamped(blue)),
                     opacity: 1)
    }
}

enum Palette {
    static let rail = Color(hex: "#1a1b1e")
    static let panel = Color(hex: "#232428")
    static let surface = Color(hex: "#2b2d31")
    static let surfaceHigh = Color(hex: "#313338")
    static let surfaceLow = Color(hex: "#1e1f22")
    static let text = Color(hex: "#f2f3f5")
    static let textMuted = Color(hex: "#b5bac1")
    static let textDim = Color(hex: "#80848e")
    static let accent = Color(hex: "#5865f2")
    static let green = Color(hex: "#248046")
    static let greenBright = Color(hex: "#23a559")
    static let red = Color(hex: "#da373c")
    static let redDim = Color(hex: "#3c2a2c")
    static let badge = Color(hex: "#f23f43")
    static let online = Color(hex: "#23a559")
    static let divider = Color.white.opacity(0.06)
}

extension Array where Element == String {
    var colorList: [Color] {
        isEmpty ? [Palette.surface, Palette.surfaceLow] : map { Color(hex: $0) }
    }
}

extension String {
    var trimmedText: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = 22
    var corners: UIRectCorner = [.topLeft, .topRight]

    func path(in rect: CGRect) -> Path {
        let bezier = UIBezierPath(roundedRect: rect,
                                  byRoundingCorners: corners,
                                  cornerRadii: CGSize(width: radius, height: radius))
        return Path(bezier.cgPath)
    }
}
