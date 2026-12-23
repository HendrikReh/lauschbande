import SwiftUI
import UIKit

/// tvOS erlaubt Apps keinen eigenen Bildschirmschoner für das ganze Gerät. Solange Musik läuft,
/// hält die App deshalb den von Apple zurück und zeigt selbst die Tanzszene im Vollbild.
struct DanceWatch: Equatable {
    var remoteUse: Int
    var isOn: Bool

    /// Zwei Minuten ohne Fernbedienung. Zum Testen: Startargument `-DanceAfter 5`.
    static let startsAfter: Double = {
        let seconds = UserDefaults.standard.double(forKey: "DanceAfter")
        return seconds > 0 ? seconds : 120
    }()
    static let restsAfter = 3.0 * 60 * 60
}

/// Fängt in der Tanzszene jeden Tastendruck ab, damit er nur zurückführt und nichts auslöst.
struct DanceExit: View {
    let action: () -> Void
    @FocusState private var isFocused: Bool

    var body: some View {
        Button(action: action) { Color.clear.contentShape(Rectangle()) }
            .buttonStyle(Invisible())
            .focused($isFocused)
            .onAppear { isFocused = true }
            .onMoveCommand { _ in action() }
            .onExitCommand(perform: action)
            .accessibilityLabel("Tanzszene. Drücke eine Taste, um zurückzukehren.")
    }

    private struct Invisible: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View { configuration.label }
    }
}

/// Meldet jede Berührung und jeden Tastendruck der Fernbedienung, ohne sie zu verbrauchen.
struct RemoteWatcher: UIViewRepresentable {
    let onUse: () -> Void

    func makeUIView(context: Context) -> Probe { Probe() }
    func updateUIView(_ view: Probe, context: Context) { view.recognizer.onUse = onUse }

    final class Probe: UIView {
        let recognizer = Recognizer()

        override func didMoveToWindow() {
            super.didMoveToWindow()
            recognizer.view?.removeGestureRecognizer(recognizer)
            window?.addGestureRecognizer(recognizer)
        }
    }

    final class Recognizer: UIGestureRecognizer {
        var onUse: () -> Void = {}

        init() {
            super.init(target: nil, action: nil)
            // Ohne diese Liste meldet tvOS Tastendrücke gar nicht erst.
            let all: [UIPress.PressType] = [.upArrow, .downArrow, .leftArrow, .rightArrow, .select, .menu, .playPause]
            allowedPressTypes = all.map { NSNumber(value: $0.rawValue) }
            allowedTouchTypes = [UITouch.TouchType.direct, .indirect].map { NSNumber(value: $0.rawValue) }
            cancelsTouchesInView = false
            delaysTouchesEnded = false
        }

        override func canPrevent(_ other: UIGestureRecognizer) -> Bool { false }
        override func canBePrevented(by other: UIGestureRecognizer) -> Bool { false }

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) { report() }
        override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent) { report() }

        private func report() {
            state = .failed
            onUse()
        }
    }
}
