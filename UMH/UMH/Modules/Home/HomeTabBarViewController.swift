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
        viewModel = HomeMainViewModel()
        guard let userComesFromSignUp = viewModel?.credentialManager.userComesFromSignUp else { return }
        // guard let userComesFromOfflineMode = viewModel?.credentialManager.userComesFromOfflineMode else { return }
        if userComesFromSignUp {
            biometricConfiguration()
        } else {
            if let isUserCompleted = viewModel?.credentialManager.userCompletesTheirProfile {
                if !isUserCompleted {
                    completeProfile()
                }
            } else {
                print("isUserCompleted is nil or data is not available yet")
            }
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupTabBar()
    }
}

extension HomeTabBarViewController {
    private func setupTabBar() {
        
        let profileMain = ViewControllerFactory.profileMain
        let cardsOrGiftsSelector = ViewControllerFactory.cardsOrGiftsSelector
        let homeMainView = ViewControllerFactory.homeMainView()
        let favoritesOrNotesSelector = ViewControllerFactory.favoritesOrNotes
        let legacy = ViewControllerFactory.distributionsTabBarView
        
        self.setViewControllers([profileMain, cardsOrGiftsSelector, homeMainView, favoritesOrNotesSelector, legacy], animated: false)
        
        // Selected view
        if let homeIndex = self.viewControllers?.firstIndex(of: profileMain) {
            self.selectedIndex = homeIndex
        }
        
        guard let items = self.tabBar.items else { return }
        
        let images = ["profileImageHome", "lettersImage", "homeTabBarIcon", "homeImage", "legacyImage"]
        let titles = ["profileTabBar", "lettersTabBar", "homeMainView", "homeTabBar", "legacyTabBar"].map { NSLocalizedString($0, comment: "") }
        
        for (index, item) in items.enumerated() {
            if index < images.count {
                item.image = UIImage(named: images[index])
            }
            if index < titles.count {
                item.title = titles[index]
            }
        }
        
        self.tabBar.backgroundColor = .white
        self.tabBar.tintColor = UIColor(fromHex: "#273B80")
        self.tabBar.unselectedItemTintColor = UIColor(fromHex: "#BEBEBE")
    }
    
    private func biometricConfiguration() {
        guard let checkBiometrics = CredentialManager.shared.isBiometricsEnabled else { return }
        if !checkBiometrics {
            self.navigationController?.pushViewController(ViewControllerFactory.genericInformationWhiteModal(type: .biometricsModal), animated: true)
        } else if let isUserCompleted = viewModel?.credentialManager.userCompletesTheirProfile {
            if !isUserCompleted {
                completeProfile()
            }
        } else {
            completeProfile()
        }
    }
    
    private func completeProfile() {
        self.navigationController?.pushViewController(ViewControllerFactory.nameProfileCreation, animated: true)
    }
    
    private func fetchUserData() {
        viewModel?.getAndUpdateUserData(completion: { error in
            DispatchQueue.main.async {
                if let error = error {
                    // Manage error
                    print("Error occurred: \(error.localizedDescription)")
                } else {
                    // Manage success
                }
            }
        })
    }
}
