import SwiftUI

struct Video: Identifiable {
    let id: String
    var title: String
    var channel: String
    var views: String
    var age: String
    var length: String
    var thumb: ImageResource
    var avatar: ImageResource
    var music = false

    static let possum = Video(id: "possum", title: "Polly Polly Possum EXPLAINED!", channel: "MrToucan Explains Memes", views: "22",
                              age: "56 min ago", length: "2:45", thumb: .thumbPossum, avatar: .avatarToucan)
    static let drive = Video(id: "drive", title: "Drive Around Earth In Lamborghini, Keep It!", channel: "MrBeast", views: "3.5M",
                             age: "2h ago", length: "49:40", thumb: .thumbDrive, avatar: .avatarBeast)
    static let insane = Video(id: "insane", title: "They're Actually Insane", channel: "penguinz0", views: "226K",
                              age: "1h ago", length: "13:26", thumb: .thumbInsane, avatar: .avatarPenguin)
    static let good = Video(id: "good", title: "Chronicle Has the PERFECT Villain Origin", channel: "Toona03", views: "1M",
                            age: "8d ago", length: "8:50", thumb: .thumbGood, avatar: .avatarToona)
    static let halfAlive = Video(id: "half", title: "Half Alive (From The Hunger Games: Sunrise on the Reaping - The Album) (Official Video)",
                                 channel: "Mckenna Grace and The Hunger Games", views: "6.9M", age: "2w ago", length: "4:02",
                                 thumb: .thumbHalfAlive, avatar: .avatarMe, music: true)
    /// Only a sliver of this card is visible in the recording.
    static let carly = Video(id: "carly", title: "Carly (Official Video)", channel: "Carly", views: "–", age: "", length: "3:10",
                             thumb: .thumbCarly, avatar: .avatarMe, music: true)
}

struct Channel: Identifiable {
    let id: Int
    var name: String
    var image: ImageResource
    static let all = [
        Channel(id: 0, name: "xQc Games", image: .chan0), Channel(id: 1, name: "xQc", image: .chan1),
        Channel(id: 2, name: "Theo - t3.gg", image: .chan2), Channel(id: 3, name: "Modern MBA", image: .chan3),
        Channel(id: 4, name: "penguinz0", image: .chan4),
    ]
}
