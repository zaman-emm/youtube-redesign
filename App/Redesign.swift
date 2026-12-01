import SwiftUI

enum AppTab: Hashable { case home, subs, shorts }

struct RedesignRoot: View {
    @Binding var layout: Layout
    @State private var tab = AppTab.home
    @State private var listing = false

    /// Commands that each need more input, hence the ellipses.
    private static let create = UIMenu(title: "", children: [
        UIAction(title: "Create Short…", image: UIImage(systemName: "video.badge.plus")) { _ in },
        UIAction(title: "Upload Video…", image: UIImage(systemName: "square.and.arrow.up")) { _ in },
        UIAction(title: "Go Live…", image: UIImage(systemName: "dot.radiowaves.left.and.right")) { _ in },
        UIAction(title: "Create Post…", image: UIImage(systemName: "square.and.pencil")) { _ in },
    ])

    var body: some View {
        Tabs.Root(selection: $tab) {
            Tabs.Tab("Home", image: .home, selectedImage: .homeFill, value: .home) { HomeScreen(layout: $layout) }
            Tabs.Tab("Subs", image: .subs, selectedImage: .subsFill, value: .subs) { SubsScreen(layout: $layout) { listing = true } }
                .contextMenu {
                    Button("All channels", systemImage: "person.2") { listing = true }
                    Button("Latest videos", systemImage: "play.rectangle") { tab = .subs }
                }
            Tabs.Tab("Shorts", image: .shorts, selectedImage: .shortsFill, value: .shorts) { ShortsScreen(fillsScreen: true) }
        }
        .tabSpacing(Metric.tabSpacing)
        .indicatorSize(width: Metric.lens.width, height: Metric.lens.height)
        .indicatorColor(.white.opacity(0.16))
        .iconTint(Palette.text, selected: .white)
        .tabAccessory("Create", image: .plus, menu: Self.create)
        .background(Palette.page)
        .sheet(isPresented: $listing) { ChannelSheet() }
    }
}

struct HomeScreen: View {
    @Binding var layout: Layout
    private static let topics = ["All", "Music", "Live", "Gaming", "News", "Podcasts"]
    @State private var topic = "All"

    var body: some View {
        Group {
            switch topic {
            case "All": HomeFeed()
            case "Music": MusicFeed()
            default: EmptyFeed(title: "Nothing in \(topic) yet")
            }
        }
        .header {
            TopBar(layout: $layout, showsProfile: true)
            pills
        }
        .background(Palette.page)
    }

    private var pills: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            GlassEffectContainer(spacing: 0) {
                HStack(spacing: 8) {
                    ForEach(Self.topics, id: \.self) { pill($0) }
                }
                .padding(.horizontal, 16)
            }
        }
        .scrollClipDisabled()
        .frame(height: 52)
    }

    private func pill(_ name: String) -> some View {
        Button(name) { withAnimation(.spring(duration: 0.25, bounce: 0)) { topic = name } }
            .buttonStyle(GlassPill(selected: topic == name))
            .accessibilityAddTraits(topic == name ? .isSelected : [])
    }
}

/// Apple Fitness's pills at the system's medium button height. The touch target stays 44pt.
struct GlassPill: ButtonStyle {
    let selected: Bool
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(selected ? .black : .white)
            .padding(.horizontal, 13).frame(height: Metric.pill)
            .glassEffect(selected ? .regular.tint(Color(hex: 0xF9F9F9)).interactive() : .regular.interactive(), in: .capsule)
            .frame(height: 44).contentShape(.rect)
    }
}

struct SubsScreen: View {
    @Binding var layout: Layout
    var all: () -> Void
    var body: some View {
        SubsFeed(videos: [.insane, .drive, .possum], all: all)
            .header { TopBar(layout: $layout, showsProfile: true) }
        .background(Palette.page)
    }
}

struct ChannelSheet: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("All channels").font(.system(size: 18, weight: .bold)).padding(.horizontal, 20).padding(.vertical, 12)
            ForEach(Channel.all) { channel in
                HStack(spacing: 16) {
                    Image(channel.image).resizable().frame(width: 40, height: 40).clipShape(.circle)
                    Text(channel.name).font(.system(size: 16))
                    Spacer()
                }
                .padding(.horizontal, 20).frame(height: 56)
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 20)
        .foregroundStyle(Palette.text)
        .presentationDetents([.height(390)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Palette.surface)
    }
}

extension View {
    /// A bar the content scrolls under, darkened so thumbnails don't wash over it.
    func header(@ViewBuilder content: () -> some View) -> some View {
        scrollEdgeEffectStyle(.soft, for: .top)
            .safeAreaBar(edge: .top, spacing: 0) {
                VStack(spacing: 0, content: content)
                    .background {
                        LinearGradient(stops: [.init(color: Palette.page, location: 0), .init(color: Palette.page, location: 0.7),
                                               .init(color: Palette.page.opacity(0.88), location: 0.87), .init(color: Palette.page.opacity(0), location: 1)],
                                       startPoint: .top, endPoint: .bottom)
                            .padding(.bottom, -16)
                            .ignoresSafeArea(edges: .top)
                            .allowsHitTesting(false)
                    }
            }
    }
}

/// A 44pt circle of the system's glass around an icon.
struct GlassIcon<Icon: View>: View {
    let label: String
    @ViewBuilder let icon: Icon

    var body: some View {
        Button {} label: { icon.frame(width: Metric.button, height: Metric.button).contentShape(.circle) }
            .buttonStyle(.plain)
            .foregroundStyle(.white)
            .glassEffect(.regular.interactive(), in: .circle)
            .accessibilityLabel(label)
    }
}
