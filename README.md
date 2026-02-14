# LayoutOrientation

A Swift Package that renders SwiftUI views in a specific orientation, independent of the device's actual orientation.

![Screenshot](Screenshot.png)

## Requirements

- iOS 17.0+
- Swift 6.0+

## Installation

Add this package to your Xcode project using Swift Package Manager:

```
https://github.com/bonney/LayoutOrientation.git
```

## Usage

Apply the `.layoutOrientation(_:)` modifier to any SwiftUI view:

```swift
import LayoutOrientation
import SwiftUI

struct ContentView: View {
    var body: some View {
        MyView()
            .layoutOrientation(.landscapeLeft)
    }
}
```

### Available Orientations

- `.portrait`
- `.portraitUpsideDown`
- `.landscapeLeft`
- `.landscapeRight`

## How It Works

The modifier wraps your content in a container that:
- Applies a rotation transform to render content at the specified angle
- Adjusts bounds to match the target orientation's dimensions
- Overrides trait collections so size classes reflect the target orientation

This allows you to display landscape content within a portrait app (or vice versa) without changing the device orientation.
