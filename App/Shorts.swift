import SwiftUI

/// Positions are centres measured from the screenshot, in a 402 × 874pt screen.
struct ShortsScreen: View {
    /// Carries the video on under the tab bar, blurred. Off in the rebuilt current layout, which has a black strip there.
    var fillsScreen = false
    @State private var liked = false
    @State private var saved = false
    @State private var subscribed = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.black
            if fillsScreen {
                FilledVideo(video: Image(.posterShort))
                Capsule().fill(.white.opacity(0.35)).frame(height: 2)
                    .overlay(alignment: .leading) { Capsule().fill(.white).frame(width: 12) }
                    .padding(.horizontal, 16)
                    .offset(y: 775)
            } else {
                Color.clear.frame(height: 774)
                    .overlay(alignment: .top) { Image(.posterShort).resizable().scaledToFill() }
                    .clipped()
                Rectangle().fill(.white.opacity(0.35)).frame(height: 2)
                    .overlay(alignment: .leading) { Rectangle().fill(.white).frame(width: 4) }
                    .offset(y: 773.5)
            }
            top
            details
            rail
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .ignoresSafeArea()
    }

    @ViewBuilder private var top: some View {
        if fillsScreen {
            GlassEffectContainer(spacing: 0) {
                HStack(spacing: Metric.buttonGap) {
                    GlassIcon(label: "Search") { Image(.search).resizable().frame(width: 21, height: 21) }
                    GlassIcon(label: "More options") { Image(systemName: "ellipsis").font(.system(size: 17, weight: .bold)) }
                }
            }
            .position(x: 336, y: 84)
        } else {
            plainTop
        }
    }

    private var plainTop: some View {
        Group {
            Button {} label: { Image(.search).resizable().frame(width: 24, height: 24).frame(width: 44, height: 44) }
                .accessibilityLabel("Search").position(x: 324, y: 86)
            Button {} label: { Image(systemName: "ellipsis").font(.system(size: 17, weight: .bold)).frame(width: 44, height: 44) }
                .accessibilityLabel("More options").position(x: 372, y: 86)
        }
        .buttonStyle(PressScale())
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(.avatarChef).resizable().frame(width: 32, height: 32).clipShape(.circle)
                Text("@ChefBoyardeezzzz").font(.system(size: 14, weight: .semibold)).fixedSize()
                Button { subscribed.toggle() } label: {
                    Text(subscribed ? "Subscribed" : "Subscribe").font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(subscribed ? .white : .black)
                        .frame(width: 84, height: 32)
                        .background(subscribed ? Color.white.opacity(0.2) : .white, in: .capsule)
                }
                .buttonStyle(PressScale())
            }
            Text("The Secret To A Perfectly Toasted Bagel \(Text("@Nic ...").bold())")
                .font(.system(size: 14)).lineLimit(1).fixedSize().frame(height: 18)
        }
        .offset(x: 16, y: 702)
    }

    private var rail: some View {
        Group {
            action(Image(systemName: liked ? "heart.fill" : "heart"), "13K", "Like", tint: liked ? Palette.red : .white) { liked.toggle() }.position(x: 370, y: 443)
            action(Image(systemName: "text.bubble"), "64", "Comments") {}.position(x: 370, y: 503)
            action(Image(saved ? .saveFill : .save), "Save", "Save") { saved.toggle() }.position(x: 370, y: 563)
            action(Image(systemName: "arrowshape.turn.up.right"), "Share", "Share") {}.position(x: 370, y: 623)
            action(Image(.remix), "Remix", "Remix") {}.position(x: 370, y: 683)
            Image(.avatarChefSquare).resizable().frame(width: 28, height: 28).clipShape(.rect(cornerRadius: 6)).padding(2)
                .background(.white, in: .rect(cornerRadius: 8)).position(x: 370, y: 740)
        }
        .shadow(color: .black.opacity(0.35), radius: 2, y: 1)
    }

    private func action(_ icon: Image, _ text: String, _ label: String, tint: Color = .white, run: @escaping () -> Void) -> some View {
        Button(action: run) {
            VStack(spacing: 3) {
                icon.font(.system(size: 20, weight: .medium)).foregroundStyle(tint).frame(height: 23)
                Text(text).font(.system(size: 12, weight: .semibold)).frame(height: 16)
            }
            .frame(width: 52, height: 52).contentShape(.rect)
        }
        .buttonStyle(PressScale())
        .accessibilityLabel(label)
    }
}

/// The video at its own proportions, then its reflection down to the bottom edge. The blur
/// deepens across 743–775pt, as in Reels, so there is no line where the video ends.
private struct FilledVideo: View {
    let video: Image

    var body: some View {
        GeometryReader { screen in
            let bottom = screen.size.height
            ZStack(alignment: .top) {
                picture.frame(height: bottom, alignment: .top).clipped()
                blurred(6, from: 740, to: 756, of: bottom)
                blurred(16, from: 750, to: 768, of: bottom)
                blurred(36, from: 760, to: 788, of: bottom)
                LinearGradient(stops: [.init(color: .black.opacity(0), location: 690 / bottom),
                                       .init(color: .black.opacity(0.28), location: 775 / bottom),
                                       .init(color: .black.opacity(0.66), location: 1)],
                               startPoint: .top, endPoint: .bottom)
            }
            .frame(width: screen.size.width, height: bottom, alignment: .top)
            .clipped()
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private var picture: some View {
        VStack(spacing: 0) {
            frame
            frame.scaleEffect(y: -1)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var frame: some View { video.resizable().aspectRatio(1206 / 2314, contentMode: .fit) }

    private func blurred(_ radius: CGFloat, from: CGFloat, to: CGFloat, of height: CGFloat) -> some View {
        picture
            .frame(height: height, alignment: .top)
            .clipped()
            .blur(radius: radius, opaque: true)
            .mask {
                LinearGradient(stops: [.init(color: .clear, location: from / height), .init(color: .black, location: to / height)],
                               startPoint: .top, endPoint: .bottom)
            }
    }
}
