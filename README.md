# YouTube redesign concept

An unofficial redesign of the YouTube iOS app, built in SwiftUI with Liquid Glass. It's a design concept: videos don't play, and several buttons and categories are placeholders.

| Original layout (rebuilt) | Redesign |
| :---: | :---: |
| <img src="Screens/readme/original.png" width="300" alt="The original layout rebuilt: Home, Subs, Music, Live and More in a top row, with Home, Shorts, create and profile in the bottom bar"> | <img src="Screens/readme/home.png" width="300" alt="The redesign: glass category pills at the top, and a glass tab bar with Home, Subs and Shorts beside a separate create button"> |

## Screens

| Subs | Shorts |
| :---: | :---: |
| <img src="Screens/readme/subs.png" width="300" alt="Subs tab with the channel row above the feed"> | <img src="Screens/readme/shorts.png" width="300" alt="Shorts filling the whole screen, with the video's own blurred colors behind the glass tab bar"> |
| **Create menu** | **Hold menu on Subs** |
| <img src="Screens/readme/create-menu.png" width="300" alt="Create menu open above the plus button: Short, Upload Video, Go Live and Post"> | <img src="Screens/readme/hold-menu.png" width="300" alt="Holding the Subs tab raises it and opens a menu with All channels and Latest videos"> |

## What changed

**Navigation**
- The bottom bar is Home, Subs and Shorts. Subs moved down from the top row.
- Create (+) is its own button beside the tabs, because it's an action rather than a place.
- Profile moved to the top right, next to notifications and search.
- The top row holds only categories, and only on Home.

**Glass**
- The whole tab bar is interactive Liquid Glass. It lights up, stretches and springs back when pulled.
- Notifications, search and profile are matching glass buttons, and the categories are glass pills.
- The glass is as clear as it can be while keeping white icons readable: 3.2:1 was the lowest contrast measured over the sample thumbnails.

**Interaction**
- Tap a tab, or drag the lens between tabs. Hold Subs for a menu.
- Pages slide in the direction the lens moves.
- The + opens its menu when tapped.

**Shorts**
- The video fills the whole screen, with its own blurred colors under the tab bar instead of a black strip.

## Run it

The deployment target is iOS 26. It was built and tested with Xcode 27.2 on the iPhone 17 simulator (iOS 27.2), and hasn't been run on a physical iPhone. The layout is sized for a 402×874pt screen.

1. Open `TubeTabs.xcodeproj` and run the `TubeTabs` scheme.
2. Hold the YouTube logo to switch between the redesign and the rebuilt original.

The Xcode project is generated from `project.yml`. Run `xcodegen generate` after adding files. The UI tests are in `UITests`.

## Credits

- **Design direction and concept:** [zaman-emm](https://github.com/zaman-emm).
- **Tabs:** built on [sunniekapar/tabs](https://github.com/sunniekapar/tabs) by Sunnie Kapar, used under the [MIT License](App/Tabs/LICENSE). The draggable lens and the hold menu come from it. The glass bar, separate create button and page slide were added here, and the original files were modified to fit them.
- **Inspiration:** Instagram Reels for the full-screen Shorts, and Apple Fitness for the category pills.
- **Sample content:** thumbnails, avatars, titles and names belong to their creators, including MrBeast, penguinz0, Toona03, MrToucan Explains Memes, @ChefBoyardeezzzz, xQc, Theo (t3.gg), Modern MBA, Carly, and Mckenna Grace and The Hunger Games. They're shown only to illustrate the design.

## Disclaimer

Not affiliated with, endorsed by or connected to YouTube or Google. YouTube and its logo are trademarks of Google LLC. The MIT License above covers the code from sunniekapar/tabs in `App/Tabs`. It doesn't cover the thumbnails, avatars, logo or other third-party content.
