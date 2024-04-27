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
        let profileMain = ProfileMainViewController()
        profileMain.viewModel = ProfileMainViewModel()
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
    
    private func intialConfiguration() {
        guard let checkBiometrics =  CredentialManager.shared.isBiometricsEnabled else { return }
        if !checkBiometrics {
            self.navigationController?.pushViewController(ViewControllerFactory.genericInformationWhiteModal(type: .biometricsModal), animated: true)
        }
    }
}
