import SwiftUI

struct Logo: View {
    @Binding var layout: Layout
    var body: some View {
        HStack(spacing: 2) {
            UnevenRoundedRectangle(cornerRadii: .init(topLeading: 5, bottomLeading: 5, bottomTrailing: 5, topTrailing: 5), style: .continuous)
                .fill(Palette.red).frame(width: 29.3, height: 20)
                .overlay { Play().fill(.white).frame(width: 7.6, height: 8.6).offset(x: 0.6) }
            Text("Premium").font(.system(size: 23.5, weight: .semibold).width(.compressed)).foregroundStyle(.white)
                .fixedSize().scaleEffect(x: 1.01, anchor: .leading)
        }
        .contentShape(.rect)
        .onLongPressGesture { layout = layout == .current ? .redesign : .current }
        .accessibilityLabel("Premium")
        .accessibilityHint("Touch and hold to switch between the current layout and the redesign")
    }

    private struct Play: Shape {
        func path(in r: CGRect) -> Path {
            Path { $0.move(to: .zero); $0.addLine(to: CGPoint(x: r.maxX, y: r.midY)); $0.addLine(to: CGPoint(x: 0, y: r.maxY)); $0.closeSubpath() }
        }
    }
}

struct TopBar: View {
    @Binding var layout: Layout
    var showsProfile = false
    var body: some View {
        HStack(spacing: 0) {
            Logo(layout: $layout)
            Spacer()
            if showsProfile {
                GlassEffectContainer(spacing: 0) {
                    HStack(spacing: Metric.buttonGap) {
                        GlassIcon(label: "Notifications, more than 9") { Image(.bell).resizable().frame(width: 22, height: 22) }
                        GlassIcon(label: "Search") { Image(.search).resizable().frame(width: 21, height: 21) }
                        GlassIcon(label: "You") {
                            Image(.avatarMe).resizable().frame(width: Metric.picture, height: Metric.picture).clipShape(.circle)
                        }
                    }
                }
                // Placed like a system bar button's badge. Over the glass, so it stays crisp.
                .overlay(alignment: .topLeading) {
                    Text("9+").font(.system(size: 12, weight: .medium)).foregroundStyle(.white)
                        .frame(width: 24, height: 18).background(Palette.badge, in: .capsule)
                        .offset(x: 24, y: -2.5)
                        .allowsHitTesting(false).accessibilityHidden(true)
                }
            } else {
                Button {} label: {
                    Image(.bell).resizable().frame(width: 24, height: 24).foregroundStyle(Palette.text)
                        .overlay(alignment: .topTrailing) {
                            Text("9+").font(.system(size: 12, weight: .medium)).foregroundStyle(.white)
                                .frame(width: 24, height: 14.7).background(Palette.badge, in: .capsule)
                                .padding(2).background(showsProfile ? Palette.page : Palette.header, in: .capsule)
                                .offset(x: 14, y: -3.5)
                        }
                }
                .accessibilityLabel("Notifications, more than 9")
                .padding(.trailing, 20)
                Button {} label: { Image(.search).resizable().frame(width: 24, height: 24).foregroundStyle(Palette.text) }
                    .accessibilityLabel("Search")
            }
        }
        .buttonStyle(PressScale())
        .padding(.leading, 16)
        .padding(.trailing, 16)
        .frame(height: 44)
    }
}
