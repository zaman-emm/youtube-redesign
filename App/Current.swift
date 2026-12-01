import SwiftUI

/// The app as recorded, kept as the reference the redesign is compared with.
struct CurrentRoot: View {
    @Binding var layout: Layout
    enum Page: String, CaseIterable { case Home, Subs, Music, Live, More }
    @State private var page = Page.Subs
    @State private var tab = 0
    @Namespace private var pill

    var body: some View {
        ZStack(alignment: .bottom) {
            if tab == 1 { ShortsScreen() } else { home }
            bar
        }
        .ignoresSafeArea(edges: .bottom)
        .animation(.easeOut(duration: 0.2), value: tab)
    }

    private var home: some View {
        VStack(spacing: 0) {
            TopBar(layout: $layout)
            topTabs
            TabView(selection: $page) {
                ForEach(Page.allCases, id: \.self) { page in
                    Group {
                        switch page {
                        case .Home: HomeFeed()
                        case .Subs: SubsFeed {}
                        case .Music: MusicFeed()
                        default: EmptyFeed(title: "Not in the recording")
                        }
                    }
                    .tag(page)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .background(Palette.page)
            .ignoresSafeArea(edges: .bottom)
        }
        .background(Palette.header)
    }

    private var topTabs: some View {
        HStack(spacing: -3.9) {
            ForEach(Page.allCases, id: \.self) { item in
                Button { withAnimation(.spring(duration: 0.35, bounce: 0)) { page = item } } label: {
                    Text(item.rawValue).font(.system(size: 16, weight: .medium)).foregroundStyle(Palette.text)
                        .padding(.horizontal, 10.3).frame(height: 36)
                        .background {
                            if page == item {
                                Capsule().fill(LinearGradient(colors: [Color(hex: 0x4C1F29), Color(hex: 0x262628)], startPoint: .topLeading, endPoint: .center))
                                    .stroke(.white.opacity(0.06), lineWidth: 1)
                                    .matchedGeometryEffect(id: "pill", in: pill)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding(.leading, 16).padding(.top, 7).padding(.bottom, 6)
    }

    private var bar: some View {
        HStack(spacing: 0) {
            item(0, tab == 0 ? .homeFill : .home, "Home")
            item(1, tab == 1 ? .shortsFill : .shorts, "Shorts")
            Image(.create).frame(width: 90).foregroundStyle(Palette.text)
            Image(.avatarMe).resizable().frame(width: 24, height: 24).clipShape(.circle).frame(width: 90)
        }
        .frame(width: 361, height: 52)
        .background(alignment: .leading) {
            Capsule().fill(.white.opacity(0.16)).frame(width: 82, height: 44).offset(x: 4.5 + CGFloat(tab) * 90)
                .animation(.spring(duration: 0.35, bounce: 0.15), value: tab)
        }
        .background(.black.opacity(0.5), in: .capsule)
        .glassEffect(.clear, in: .capsule)
        .padding(.bottom, 34)
    }

    private func item(_ index: Int, _ image: ImageResource, _ label: String) -> some View {
        Button { tab = index } label: { Image(image).frame(width: 90, height: 52).contentShape(.rect) }
            .buttonStyle(.plain).foregroundStyle(Palette.text).accessibilityLabel(label)
    }
}
