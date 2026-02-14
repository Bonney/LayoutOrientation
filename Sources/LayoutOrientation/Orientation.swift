import Foundation

public enum Orientation: String, Hashable, Identifiable, CaseIterable {
    case portrait
    case portraitUpsideDown
    case landscapeLeft
    case landscapeRight
    public var id: String { rawValue }
}
