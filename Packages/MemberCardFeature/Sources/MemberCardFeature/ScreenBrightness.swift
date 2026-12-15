import UIKit

enum ScreenBrightness {
    private static var saved: CGFloat?

    static func raiseToMaximum() {
        let screen = UIScreen.main
        if saved == nil {
            saved = screen.brightness
        }
        screen.brightness = 1
    }

    static func restore() {
        guard let saved else { return }
        UIScreen.main.brightness = saved
        self.saved = nil
    }
}
