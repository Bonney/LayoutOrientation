import SwiftUI

extension View {
    public func layoutOrientation(_ orientation: Orientation) -> some View {
        self.modifier(
            OrientationOverrideModifier(orientation)
        )
    }
}
