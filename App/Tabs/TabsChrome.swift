import SwiftUI

// Additions to sunniekapar/tabs: a glass platter under the tabs, and one detached
// glass button beside it.

@available(iOS 26.0, *)
struct TabsChrome {
    struct Accessory {
        var title: String
        var image: UIImage
        var menu: UIMenu
    }

    var accessory: Accessory?

    /// The segment is 2pt larger than the lens all round, so the lens ends up 4pt inside the bar.
    static let inset: CGFloat = 2
    static let gap: CGFloat = 12
    /// Measured with the 16% highlight: white icons keep 3.2:1 over the brightest thumbnails. 3:1 is
    /// the minimum. Clear glass is more see-through, but drops to 1.8:1 even with three times the tint.
    static let tint = UIColor.black.withAlphaComponent(0.1)

    @MainActor static func glass() -> UIGlassEffect {
        let glass = UIGlassEffect(style: .regular)
        glass.tintColor = tint
        glass.isInteractive = true
        return glass
    }

    /// The system's bar sits 21pt above the bottom of the screen, 13pt into the 34pt safe area.
    static let drop: CGFloat = 13

    func side(_ style: TabsBar.Style) -> CGFloat { style.segment.height + Self.inset * 2 }

    /// Height of the bar's centre above the bottom safe area, where the menu panel measures from.
    func centre(_ style: TabsBar.Style) -> CGFloat { side(style) / 2 - Self.drop }

    /// How far the tabs sit left of the screen's centre to make room for the button.
    func shift(_ style: TabsBar.Style) -> CGFloat { accessory == nil ? 0 : -(side(style) + Self.gap) / 2 }
}

@available(iOS 26.0, *)
extension EnvironmentValues {
    @Entry var tabsChrome = TabsChrome()
}

@available(iOS 26.0, *)
extension View {
    /// One detached button beside the tabs. It opens `menu`, which grows out of the button's own glass.
    func tabAccessory(_ title: String, image: ImageResource, menu: UIMenu) -> some View {
        transformEnvironment(\.tabsChrome) { $0.accessory = .init(title: title, image: UIImage(resource: image), menu: menu) }
    }
}

/// The tabs' glass. They sit inside it, so a touch on them also reaches the interactive glass:
/// it lights up under the finger and the whole bar, icons and lens included, stretches with a pull.
@available(iOS 26.0, *)
final class TabsGlass: UIVisualEffectView {
    private weak var bar: UIView?

    init(frame: CGRect) {
        super.init(effect: TabsChrome.glass())
        self.frame = frame
        cornerConfiguration = .capsule()
    }

    required init?(coder: NSCoder) { fatalError() }

    func hold(_ bar: UIView) {
        self.bar = bar
        bar.autoresizingMask = []
        contentView.addSubview(bar)
    }

    /// A raised lens and its menu reach above the glass, where its content view takes no touches.
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        super.point(inside: point, with: event) ? super.hitTest(point, with: event) : bar?.hitTest(convert(point, to: bar), with: event)
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        super.point(inside: point, with: event) || bar.map { $0.point(inside: convert(point, to: $0), with: event) } == true
    }
}

/// The system's glass button, so pressing, stretching, morphing into the menu and the
/// accessibility settings are all the system's own.
@available(iOS 26.0, *)
struct TabsAccessoryButton: UIViewRepresentable {
    let accessory: TabsChrome.Accessory
    let tint: UIColor
    let side: CGFloat

    func makeUIView(context: Context) -> UIButton {
        // Prominent, because plain `glass()` ignores a tint.
        var configuration = UIButton.Configuration.prominentGlass()
        configuration.cornerStyle = .capsule
        configuration.contentInsets = .zero
        configuration.baseBackgroundColor = TabsChrome.tint
        let button = UIButton(configuration: configuration)
        button.showsMenuAsPrimaryAction = true
        return button
    }

    func updateUIView(_ button: UIButton, context: Context) {
        button.configuration?.image = accessory.image
        button.configuration?.baseForegroundColor = tint
        button.accessibilityLabel = accessory.title
        if button.menu !== accessory.menu { button.menu = accessory.menu }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UIButton, context: Context) -> CGSize? { CGSize(width: side, height: side) }
}
