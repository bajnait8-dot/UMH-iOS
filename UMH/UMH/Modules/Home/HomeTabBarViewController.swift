//
//  HomeTabBarViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 12/01/24.
//

import UIKit

class HomeTabBarViewController: UITabBarController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBar()
        configuration()
    }
}

extension HomeTabBarViewController {
    private func setupTabBar() {
        let homeMain = HomeMainViewController()
        let profileMain = ProfileMainViewController()
        self.setViewControllers([profileMain, homeMain], animated: false)
        guard let items = self.tabBar.items else { return }
        let images = ["profileImageHome", "homeImage"]
        for x in 0..<min(items.count, images.count) {
            items[x].image = UIImage(named: images[x])
            items[x].title = (x == 0) ? "\(NSLocalizedString("profileTabBar", comment: ""))" : "\(NSLocalizedString("homeTabBar", comment: ""))"
        }
        self.tabBar.backgroundColor = .white
        self.tabBar.tintColor = UIColor(fromHex: "#5C7190")
    }
    
    private func configuration() {
        guard let checkBiometrics =  CredentialManager.shared.isBiometricsEnabled else { return }
        if !checkBiometrics {
            self.navigationController?.pushViewController(ViewControllerFactory.genericInformationWhiteModal(type: .biometricsModal), animated: true)
        }
    }
}
