import UIKit

enum AppAppearance {
    static var packerPrimary: UIColor {
        UIColor(red: 0x3F / 255.0, green: 0x4E / 255.0, blue: 0x30 / 255.0, alpha: 1.0)
    }

    static var packerBackground: UIColor {
        UIColor(red: 0xED / 255.0, green: 0xEC / 255.0, blue: 0xE5 / 255.0, alpha: 1.0)
    }

    static var packerText: UIColor {
        UIColor(red: 0x14 / 255.0, green: 0x12 / 255.0, blue: 0x17 / 255.0, alpha: 1.0)
    }

    static var packerSand: UIColor {
        UIColor(red: 0xDC / 255.0, green: 0xDC / 255.0, blue: 0xD3 / 255.0, alpha: 1.0)
    }

    static func configure() {
        configureNavigationBar()
        configureToolbar()
        configureBarButton()
    }

    private static func configureNavigationBar() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = packerBackground
        appearance.shadowColor = .clear

        appearance.titleTextAttributes = [
            .foregroundColor: packerText,
            .font: UIFont(name: "Aspekta-700", size: 17) ?? UIFont.boldSystemFont(ofSize: 17)
        ]
        appearance.largeTitleTextAttributes = [
            .foregroundColor: packerText,
            .font: UIFont(name: "Aspekta-700", size: 32) ?? UIFont.boldSystemFont(ofSize: 32)
        ]

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        UINavigationBar.appearance().tintColor = packerText
    }

    private static func configureToolbar() {
        let appearance = UIToolbarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = packerBackground
        appearance.shadowColor = .clear
        UIToolbar.appearance().standardAppearance = appearance
        UIToolbar.appearance().scrollEdgeAppearance = appearance
        UIToolbar.appearance().compactAppearance = appearance
        UIToolbar.appearance().tintColor = packerText
    }

    private static func configureBarButton() {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont(name: "Aspekta-600", size: 17) ?? UIFont.systemFont(ofSize: 17, weight: .semibold),
            .foregroundColor: packerText
        ]
        UIBarButtonItem.appearance().setTitleTextAttributes(attrs, for: .normal)
        UIBarButtonItem.appearance().setTitleTextAttributes(attrs, for: .highlighted)
        UIBarButtonItem.appearance().tintColor = packerText
    }
}
