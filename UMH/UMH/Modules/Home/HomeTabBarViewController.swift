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
        fetchUserData()
        guard let uid = viewModel?.firebaseManager.auth.currentUser?.uid else { return }
        guard let userComesFromSignUp = viewModel?.credentialManager.userComesFromSignUp else { return }
        guard let isUserCompleted = viewModel?.credentialManager.userCompletesTheirProfile else { return }
        if userComesFromSignUp {
            biometricConfiguration()
        } else if !isUserCompleted {
            completeProfile()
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
    
    private func biometricConfiguration() {
        guard let checkBiometrics = CredentialManager.shared.isBiometricsEnabled else { return }
        if !checkBiometrics {
            self.navigationController?.pushViewController(ViewControllerFactory.genericInformationWhiteModal(type: .biometricsModal), animated: true)
        }
    }
    
    private func completeProfile() {
        self.navigationController?.pushViewController(ViewControllerFactory.nameProfileCreation, animated: true)
    }
    
    private func fetchUserData() {
        viewModel?.getAndUpdateUserData(completion: { error in
            if let error = error {
                // Manage error
                print("Error occurred: \(error.localizedDescription)")
            } else {
                // Manage success
            }
        })
    }
}
