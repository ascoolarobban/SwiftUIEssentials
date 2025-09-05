# SwiftUIEssentials

A collection of reusable SwiftUI components for iOS.\
Production-ready building blocks like cards, stretchy headers, buttons, and media components that help you move faster without reinventing the wheel.

---

## ✨ Features

- **VideoHeader**

  - Inline video playback with play or pause, mute, duration, and progress bar
  - Auto hide overlay controls
  - Support for thumbnails and full bleed promo mode
  - Looping playback option

- **StretchyHeader**

  - Scroll responsive header effect for detail pages
  - Configurable height and scaling

- **Card Views**

  - Media focused card layouts with gradients, overlays, and badges
  - Rounded corners and shadow presets

- **Buttons**

  - Rounded primary or secondary styles with full width layout
  - Support for icons, chevrons, loading state, and disabled handling
  - Usable as a modifier with `.essentialButtonStyle()`

---

## 📦 Installation

Add SwiftUIEssentials as a Swift Package in Xcode:

1. In Xcode, go to **File > Add Packages…**

2. Paste the repo URL:

   ```
   https://github.com/your-username/SwiftUIEssentials.git
   ```

3. Select the **SwiftUIEssentials** library.

---

## 🚀 Usage

```swift
import SwiftUI
import SwiftUIEssentials

struct DemoView: View {
    var body: some View {
        VStack(spacing: 32) {
            
            // Video Header
            VideoHeader(
                urlString: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
                autoPlay: true,
                loops: true,
                showMuteButton: true,
                isMutedByDefault: true,
                cornerRadius: 16,
                height: 240
            )
            
            // Stretchy Header
            ScrollView {
                Image("headerImage")
                    .resizable()
                    .stretchy(initialHeight: 300)
            }
            .frame(height: 300)
            
            // Buttons
            HStack {
                Button("Primary") {}
                    .buttonStyle(.primary)

                Button("Secondary") {}
                    .buttonStyle(.secondary)
            }
        }
        .padding()
    }
}
```

