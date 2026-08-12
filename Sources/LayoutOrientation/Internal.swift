import UIKit
import SwiftUI

struct OrientationOverrideModifier: ViewModifier {
    let orientation: Orientation

    init(_ orientation: Orientation) {
        self.orientation = orientation
    }

    func body(content: Content) -> some View {
        OrientationOverride(orientation) {
            content
        }
    }
}

struct OrientationOverride<Content: View>: UIViewControllerRepresentable {
    let orientation: Orientation
    @ViewBuilder let content: Content

    init(_ orientation: Orientation, @ViewBuilder content: () -> Content) {
        self.orientation = orientation
        self.content = content()
    }

    func makeUIViewController(context: Context) -> OrientationOverrideViewController {
        let hostingController = UIHostingController(rootView: content)
        // Ensure the hosted SwiftUI content doesn't paint an opaque (white)
        // background, so it respects dark mode and any underlying content.
        hostingController.view.backgroundColor = .clear
        let container = OrientationOverrideViewController(
            contentViewController: hostingController,
            orientation: orientation
        )
        return container
    }

    func updateUIViewController(_ uiViewController: OrientationOverrideViewController, context: Context) {
        // Update the hosted SwiftUI content if needed
        if let hostingController = uiViewController.children.first as? UIHostingController<Content> {
            hostingController.rootView = content
        }
        // Propagate any change to the requested orientation so seats re-rotate
        // when the layout changes (e.g. players are added or removed).
        uiViewController.updateOrientation(orientation)
    }

    // Always fill the space the parent proposes. Without this, SwiftUI falls
    // back to the hosted content's intrinsic size — which for a freshly
    // inserted seat is measured before rotation/layout settles — and hands the
    // seat a too-small frame, leaving a gap in its cell.
    func sizeThatFits(_ proposal: ProposedViewSize, uiViewController: OrientationOverrideViewController, context: Context) -> CGSize? {
        proposal.replacingUnspecifiedDimensions()
    }
}

class OrientationOverrideViewController: UIViewController {
    private let contentViewController: UIViewController
    private var orientation: Orientation

    init(contentViewController: UIViewController, orientation: Orientation = .landscapeLeft) {
        self.contentViewController = contentViewController
        self.orientation = orientation
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        addChild(contentViewController)
        view.addSubview(contentViewController.view)
        contentViewController.didMove(toParent: self)

        setupRotation()
    }

    /// Applies a new orientation to an already-loaded view controller.
    ///
    /// Called from `updateUIViewController` so that seats re-rotate when the
    /// surrounding layout changes (e.g. players are added or removed) rather
    /// than staying frozen at the orientation captured when the seat first
    /// appeared.
    func updateOrientation(_ newOrientation: Orientation) {
        guard newOrientation != orientation else { return }
        orientation = newOrientation

        // The custom `traitCollection` override derives size classes from
        // `orientation`. Explicitly push the refreshed traits to the hosted
        // content so SwiftUI re-evaluates against the new orientation.
        setOverrideTraitCollection(traitCollection, forChild: contentViewController)

        // Re-run `viewDidLayoutSubviews`, which re-applies both the rotation
        // transform and the (possibly swapped) content bounds for the new
        // orientation.
        view.setNeedsLayout()
        view.layoutIfNeeded()
    }

    private func setupRotation() {
        let angle: CGFloat
        switch orientation {
            case .portrait:
                angle = 0
            case .portraitUpsideDown:
                angle = .pi
            case .landscapeLeft:
                angle = -.pi / 2
            case .landscapeRight:
                angle = .pi / 2
        }
        contentViewController.view.transform = CGAffineTransform(rotationAngle: angle)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        // Re-apply the rotation transform on every layout pass so it stays in
        // sync with the bounds swap below. Applying it only in `viewDidLoad`
        // leaves the transform stale when SwiftUI reuses this view controller
        // across seat insertions/removals — the bounds get swapped for
        // landscape while the transform stays identity, so the content renders
        // unrotated and overflows its cell.
        setupRotation()

        // Determine if dimensions should be swapped based on orientation
        let shouldSwapDimensions = orientation == .landscapeLeft || orientation == .landscapeRight

        let rotatedBounds: CGRect
        if shouldSwapDimensions {
            // Swap dimensions for landscape rotations
            rotatedBounds = CGRect(
                x: 0,
                y: 0,
                width: view.bounds.height,
                height: view.bounds.width
            )
        } else {
            // Keep original dimensions for portrait rotations
            rotatedBounds = view.bounds
        }

        contentViewController.view.bounds = rotatedBounds
        contentViewController.view.center = CGPoint(
            x: view.bounds.midX,
            y: view.bounds.midY
        )
    }

    // CRITICAL: Override trait collection to report correct orientation
    override var traitCollection: UITraitCollection {
        let baseTraits = super.traitCollection

        // Create traits based on the target orientation
        let orientedTraits = baseTraits.modifyingTraits { mutableTraits in
            switch orientation {
                case .landscapeLeft, .landscapeRight:
                    // Landscape orientation
                    mutableTraits.horizontalSizeClass = .regular
                    mutableTraits.verticalSizeClass = .compact
                case .portrait, .portraitUpsideDown:
                    // Portrait orientation
                    mutableTraits.horizontalSizeClass = .compact
                    mutableTraits.verticalSizeClass = .regular
            }
        }

        return orientedTraits
    }

    override func overrideTraitCollection(forChild childViewController: UIViewController) -> UITraitCollection? {
        return traitCollection
    }

}

fileprivate struct DemoView: View {
    fileprivate struct Link: Identifiable, Hashable {
        let id: Int
    }

    let links: [Link] = (1...20).map { Link(id: $0) }

    var body: some View {
        NavigationStack {
            List(links) { link in
                NavigationLink(value: link) {
                    Text("Link \(link.id)")
                }
            }
            .navigationDestination(for: Link.self) { link in
                Text("Link \(link.id)")
            }
            .navigationTitle("Demo")
        }
    }
}
