import SwiftUI

/// Values measured from the recording (1206 × 2622 px, @3x). Points unless noted.
enum Palette {
    static let header = Color(hex: 0x161616)
    static let page = Color(hex: 0x111111)
    static let surface = Color(hex: 0x212121)
    static let chip = Color(hex: 0x272727)
    static let text = Color(hex: 0xEDEDED)
    static let secondary = Color(hex: 0x9F9F9F)
    static let blue = Color(hex: 0x369AFE)
    static let red = Color(hex: 0xFF002C)
    static let badge = Color(hex: 0xE1002D)
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

/// The system's own metrics, measured from a real navigation bar and tab bar on iOS 27.2.
/// Every nested shape is concentric: inner radius = outer radius − inset.
enum Metric {
    /// Header buttons: 44pt circles (radius 22), 12pt apart, 16pt from the edge.
    static let button: CGFloat = 44, buttonGap: CGFloat = 12, edge: CGFloat = 16
    /// A picture in one of them: 36pt (radius 18) with a 4pt inset.
    static let picture: CGFloat = 36
    /// A medium glass button: 34pt (radius 17).
    static let pill: CGFloat = 34
    /// Tab bar 62pt (radius 31), lens 54pt (radius 27), 4pt inset. 360pt wide with 21pt margins.
    static let lens = CGSize(width: 87, height: 54)
    static let tabSpacing: CGFloat = 95
}

/// `current` rebuilds the app in the recording. `redesign` is the proposal.
enum Layout: String { case current, redesign }

struct PressScale: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(duration: 0.2, bounce: 0), value: configuration.isPressed)
    }
}
