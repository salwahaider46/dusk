import UIKit

final class BrightnessService {
    static let shared = BrightnessService()
    private var saved: CGFloat = UIScreen.main.brightness
    private init() {}

    func dim(to level: CGFloat = 0.15) {
        saved = UIScreen.main.brightness
        UIScreen.main.brightness = level
    }

    func restore() {
        UIScreen.main.brightness = saved
    }
}
