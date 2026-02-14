import SwiftUI

#Preview {

    let exampleView = NavigationStack {
        List(0...20, id: \.self) { index in
            Text("Item #\(index)")
        }
        .navigationTitle("Preview")
    }

    VStack {
        exampleView.layoutOrientation(.landscapeLeft)
        exampleView.layoutOrientation(.landscapeRight)
    }
    .padding()
    .background(Color.black, ignoresSafeAreaEdges: .all)
}
