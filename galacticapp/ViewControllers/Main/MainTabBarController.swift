//
//  MainTabBarController.swift
//  galacticapp
//
//  Created by Manuel on 10/12/26.
//

import UIKit

final class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        configurarTabs()
        configurarEstilo()
    }

    private func configurarTabs() {
        let menuStoryboard = UIStoryboard(name: "Menu", bundle: nil)
        guard let menuVC = menuStoryboard.instantiateInitialViewController() else {
            return
        }
        let menuNav = UINavigationController(rootViewController: menuVC)
        menuNav.tabBarItem = UITabBarItem(
            title: "Menú",
            image: UIImage(systemName: "fork.knife"),
            selectedImage: UIImage(systemName: "fork.knife")
        )

        let historyStoryboard = UIStoryboard(name: "History", bundle: nil)
        guard let historyVC = historyStoryboard.instantiateInitialViewController() else {
            return
        }
        let historyNav = UINavigationController(rootViewController: historyVC)
        historyNav.tabBarItem = UITabBarItem(
            title: "Historial",
            image: UIImage(systemName: "clock.arrow.circlepath"),
            selectedImage: UIImage(systemName: "clock.arrow.circlepath.fill")
        )

        let profileStoryboard = UIStoryboard(name: "Profile", bundle: nil)
        guard let profileNav = profileStoryboard.instantiateViewController(
            withIdentifier: "PerfilNavigation"
        ) as? UINavigationController else {
            return
        }
        profileNav.tabBarItem = UITabBarItem(
            title: "Perfil",
            image: UIImage(systemName: "person.crop.circle"),
            selectedImage: UIImage(systemName: "person.crop.circle.fill")
        )

        viewControllers = [menuNav, historyNav, profileNav]
    }

    private func configurarEstilo() {
        let morado = UIColor(red: 0.45, green: 0.20, blue: 0.60, alpha: 1)

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .white

        appearance.stackedLayoutAppearance.normal.iconColor = .systemGray
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.systemGray
        ]

        appearance.stackedLayoutAppearance.selected.iconColor = morado
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: morado
        ]

        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.tintColor = morado
        tabBar.unselectedItemTintColor = .systemGray
        tabBar.isTranslucent = false
        tabBar.isHidden = false
    }
}
