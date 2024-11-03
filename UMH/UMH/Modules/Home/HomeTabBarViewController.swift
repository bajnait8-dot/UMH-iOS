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
        setTabBarHeight(height: 20)
    }
}

extension HomeTabBarViewController {
    private func setupTabBar() {
        let profileMain = ViewControllerFactory.profileMain
        let cardsOrGiftsSelector = ViewControllerFactory.cardsOrGiftsSelector
        let homeMainView = ViewControllerFactory.newHomeView()
        let favoritesOrNotesSelector = ViewControllerFactory.favoritesOrNotes
        let legacy = ViewControllerFactory.distributionsTabBarView
        
        self.setViewControllers([profileMain, cardsOrGiftsSelector, homeMainView, favoritesOrNotesSelector, legacy], animated: false)
        
        // Selected view
        if let homeIndex = self.viewControllers?.firstIndex(of: profileMain) {
            self.selectedIndex = homeIndex
        }
        
        guard let items = self.tabBar.items else { return }
        
        let images = ["profileImageHome", "lettersImage", "homeTabBarIcon", "essenceIcon", "legacyImage"]
        let titles = ["profileTabBar", "lettersTabBar", "homeMainView", "essenceTabBarTitle", "legacyTabBar"].map { NSLocalizedString($0, comment: "") }
        
        for (index, item) in items.enumerated() {
            if index < images.count {
                item.image = UIImage(named: images[index])
            }
            if index < titles.count {
                item.title = titles[index]
            }
        }
        
        // Style
        self.tabBar.backgroundColor = UIColor(fromHex: "#434E60")
        self.tabBar.tintColor = UIColor(fromHex: "#273B80")
        self.tabBar.unselectedItemTintColor = UIColor(fromHex: "#999999")
        
        // Corner Radius
        self.tabBar.layer.cornerRadius = 20
        self.tabBar.layer.masksToBounds = true
        self.tabBar.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        
        // Border
        self.tabBar.layer.borderWidth = 0.5
        self.tabBar.layer.borderColor = UIColor(fromHex: "#EFEFF0").cgColor
        
        // Shawod
        self.tabBar.layer.shadowColor = UIColor.black.cgColor
        self.tabBar.layer.shadowOffset = CGSize(width: 0, height: 3)
        self.tabBar.layer.shadowOpacity = 0.25
        self.tabBar.layer.shadowRadius = 25
        tabBar.clipsToBounds = false
    }
    
    func setTabBarHeight(height: CGFloat) {
        let tabBarHeight: CGFloat = height
        
        tabBar.frame.size.height = tabBarHeight
        tabBar.frame.origin.y = view.frame.size.height - tabBarHeight
        
        view.setNeedsLayout()
        view.layoutIfNeeded()
        
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.white
        
        let normalAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(hex: "#999999")
        ]
        let selectedAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(fromHex: "#273B80")
        ]
        
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = normalAttributes
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = selectedAttributes
        appearance.inlineLayoutAppearance.normal.titleTextAttributes = normalAttributes
        appearance.inlineLayoutAppearance.selected.titleTextAttributes = selectedAttributes
        appearance.compactInlineLayoutAppearance.normal.titleTextAttributes = normalAttributes
        appearance.compactInlineLayoutAppearance.selected.titleTextAttributes = selectedAttributes
        
        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
        
        tabBar.itemPositioning = .centered
        tabBar.setNeedsLayout()
        tabBar.layoutIfNeeded()
        
        additionalSafeAreaInsets.bottom = tabBarHeight - view.safeAreaInsets.bottom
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
                    print("Error occurred: \(error.localizedDescription)")
                } else {
                    // Manage success
                }
            }
        })
    }
}
