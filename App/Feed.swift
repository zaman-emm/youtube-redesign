import SwiftUI

struct DurationBadge: View {
    let video: Video
    var body: some View {
        HStack(spacing: 6) {
            if video.music { Image(systemName: "music.note").font(.system(size: 13, weight: .bold)) }
            Text(video.length).font(.system(size: 12, weight: .semibold)).kerning(0.2)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 7)
        .frame(height: 20)
        .background(Color(hex: 0x323230).opacity(0.88), in: .capsule)
        .padding(8)
    }
}

struct Meta: View {
    let video: Video
    var body: some View {
        HStack(spacing: 0) {
            Text(video.channel).lineLimit(1)
            if video.music { Image(systemName: "checkmark.seal.fill").font(.system(size: 9)).padding(.leading, 5) }
            Image(.views).resizable().frame(width: 11, height: 11).padding(.leading, 11)
            Text(video.views)
            Text(video.age).padding(.leading, 10)
        }
        .font(.system(size: 12))
        .foregroundStyle(Palette.secondary)
    }
}

struct Dots: View {
    var body: some View {
        Image(systemName: "ellipsis").font(.system(size: 17, weight: .bold)).foregroundStyle(Palette.text)
            .accessibilityLabel("More options")
    }
}

/// 402 × 302: a 16:9 thumbnail edge to edge, then 76pt of details.
struct VideoCard: View {
    let video: Video
    var body: some View {
        VStack(spacing: 0) {
            Color.clear.aspectRatio(16 / 9, contentMode: .fit)
                .overlay { Image(video.thumb).resizable().scaledToFill() }
                .clipped()
                .overlay(alignment: .bottomTrailing) { DurationBadge(video: video) }
            HStack(alignment: .top, spacing: 8) {
                Image(video.avatar).resizable().frame(width: 36, height: 36).clipShape(.circle)
                VStack(alignment: .leading, spacing: 5.2) {
                    Text(video.title).font(.system(size: 16, weight: .semibold)).lineSpacing(1).lineLimit(2).foregroundStyle(Palette.text)
                    Meta(video: video)
                }
                Spacer(minLength: 8)
                Dots().padding(.top, 8.7).padding(.trailing, 27.5)
            }
            .padding(.leading, 12)
            .padding(.top, 12)
            .padding(.bottom, 14)
            .frame(minHeight: 76, alignment: .top)
        }
    }
}

struct ChannelRail: View {
    var all: () -> Void
    var body: some View {
        HStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(Channel.all) { channel in
                        VStack(spacing: 4) {
                            Image(channel.image).resizable().frame(width: 56, height: 56).clipShape(.circle)
                                .overlay(alignment: .bottomTrailing) {
                                    Circle().fill(Palette.blue).frame(width: 11, height: 11).padding(3)
                                        .background(Palette.page, in: .circle).offset(x: 0.5, y: 0.5)
                                }
                            Text(channel.name).font(.system(size: 12)).foregroundStyle(Palette.text)
                                .lineLimit(1).frame(width: 56, height: 16)
                        }
                    }
                }
                .padding(.leading, 12)
            }
            .frame(width: 354, alignment: .leading)
            Button("All", action: all).font(.system(size: 12, weight: .semibold)).foregroundStyle(Palette.blue)
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity).offset(y: -8.7)
        }
        .padding(.top, 7)
        .frame(height: 99, alignment: .top)
    }
}

struct SubsFeed: View {
    /// As recorded, unless given otherwise.
    var videos: [Video] = [.possum, .drive, .possum]
    var all: () -> Void
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ChannelRail(all: all)
                ForEach(Array(videos.enumerated()), id: \.offset) { VideoCard(video: $1) }
            }
        }
        .scrollIndicators(.hidden)
        .background(Palette.page)
    }
}

struct HomeFeed: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                VideoCard(video: .drive)
                VideoCard(video: .insane)
                VideoCard(video: .good)
            }
        }
        .scrollIndicators(.hidden)
        .background(Palette.page)
    }
}

struct MusicFeed: View {
    @State private var loaded = false
    var body: some View {
        ZStack {
            Palette.page
            if loaded {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("New to you").font(.system(size: 18, weight: .bold)).foregroundStyle(Palette.text)
                            .padding(.leading, 16).frame(height: 52, alignment: .center).padding(.top, -3).padding(.bottom, 3)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(alignment: .top, spacing: 12) { card(.halfAlive); card(.carly) }.padding(.horizontal, 8)
                        }
                        .frame(height: 325, alignment: .top)
                        Image(.thumbLight).resizable().aspectRatio(1206 / 1026, contentMode: .fit)
                        Color.clear.frame(height: 120)
                    }
                }
                .scrollIndicators(.hidden)
                .transition(.opacity)
            } else {
                Spinner()
            }
        }
        .task {
            try? await Task.sleep(for: .seconds(0.7))
            withAnimation(.easeOut(duration: 0.15)) { loaded = true }
        }
    }

    private func card(_ video: Video) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(video.thumb).resizable().frame(width: 354, height: 199).clipShape(.rect(cornerRadius: 8))
                .overlay(alignment: .bottomTrailing) { DurationBadge(video: video) }
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(video.title).font(.system(size: 16, weight: .semibold)).lineSpacing(1).lineLimit(2).foregroundStyle(Palette.text)
                    Text("\(video.channel) \(Image(systemName: "checkmark.seal.fill"))   \(Image(systemName: "play"))\(video.views)   \(video.age)")
                        .font(.system(size: 12)).lineSpacing(2).lineLimit(2).foregroundStyle(Palette.secondary)
                }
                .frame(width: 320, alignment: .leading)
                Spacer(minLength: 8)
                Image(systemName: "ellipsis").font(.system(size: 12, weight: .bold)).foregroundStyle(Palette.text).padding(.top, 7)
            }
            .padding(.top, 8)
        }
        .frame(width: 354, alignment: .leading)
    }
}

struct Spinner: View {
    @State private var turning = false
    var body: some View {
        Circle().trim(from: 0, to: 0.4).stroke(.white, style: .init(lineWidth: 5, lineCap: .butt))
            .frame(width: 59, height: 59)
            .rotationEffect(.degrees(turning ? 360 : 0))
            .animation(.linear(duration: 0.8).repeatForever(autoreverses: false), value: turning)
            .onAppear { turning = true }
            .accessibilityLabel("Loading")
    }
}

struct EmptyFeed: View {
    let title: String
    var body: some View {
        Palette.page.overlay { Text(title).font(.system(size: 14)).foregroundStyle(Palette.secondary) }
    }
}
