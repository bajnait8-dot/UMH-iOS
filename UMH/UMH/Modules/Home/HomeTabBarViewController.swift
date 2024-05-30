//
//  HomeTabBarViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 12/01/24.
//

import UIKit

class HomeTabBarViewController: UITabBarController {
    
    var viewModel: HomeMainViewModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabBar()
        
        guard let uid = viewModel?.firebaseManager.auth.currentUser?.uid else { return }
        print("Actual UID are: \(uid)")
//        intialConfiguration()
        guard let checkUserFlow = viewModel?.credentialsManager.userComesFromSignUp else { return }
        if checkUserFlow {
            intialConfiguration()
        }
    }
}

extension HomeTabBarViewController {
    private func setupTabBar() {
        let homeMain = HomeMainViewController()
        let letters = LettersViewController()
        let legacy = LegacyViewController()
        let profileMain = ProfileMainViewController()
        profileMain.viewModel = ProfileMainViewModel()
        
        self.setViewControllers([profileMain, letters, homeMain, legacy], animated: false)
        
        guard let items = self.tabBar.items else { return }
        
        let images = ["profileImageHome", "lettersImage", "homeImage", "legacyImage"]
        let titles = ["profileTabBar", "lettersTabBar", "homeTabBar", "legacyTabBar"].map { NSLocalizedString($0, comment: "") }
        
        for (index, item) in items.enumerated() {
            if index < images.count {
                item.image = UIImage(named: images[index])
            }
            if index < titles.count {
                item.title = titles[index]
            }
        }
        
        self.tabBar.backgroundColor = .white
        self.tabBar.tintColor = UIColor(fromHex: "#5C7190")
    }
    
    private func intialConfiguration() {
        guard let checkBiometrics = CredentialManager.shared.isBiometricsEnabled else { return }
        if !checkBiometrics {
            self.navigationController?.pushViewController(ViewControllerFactory.genericInformationWhiteModal(type: .biometricsModal), animated: true)
        }
    }
}
