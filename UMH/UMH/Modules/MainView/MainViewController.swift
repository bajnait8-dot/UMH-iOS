//
//  ViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit
import FirebaseAuth

class MainViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        checkInternetConnection()
    }
}

extension MainViewController {
    private func checkInternetConnection() {
        if InternetConnection.isReachable() {
            Auth.auth().addStateDidChangeListener() { auth, user in
                if user != nil {
                    // Redirect to user to login screen
                    self.showLoginScreeen()
                }
            }
            checkConfigurations()
        } else {
            // Go for offline flow
        }
    }
    
    private func checkConfigurations() {
        if !UserDefaults.standard.bool(forKey: "LanguageSwitcherShown") {
            UserDefaults.standard.set(true, forKey: "LanguageSwitcherShown")
            if let appWasRestartedManually = UserDefaults.standard.value(forKey: "appWasRestartedManually") as? Bool {
                if appWasRestartedManually {
                    showOnboarding()
//                    showHome()
                } else {
                    showLanguageSelection()
                }
            } else {
                showLanguageSelection()
            }

        } else {
//            showHome()
            showOnboarding()
        }
    }
    
    private func showLanguageSelection() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.navigationController?.pushViewController(ViewControllerFactory.languageSwitcher, animated: true)
        }
    }
    
    private func showOnboarding() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5, execute: {
            self.navigationController?.pushViewController(ViewControllerFactory.onboarding, animated: true)
        })
    }
    
    private func showHome() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5, execute: {
            self.navigationController?.pushViewController(ViewControllerFactory.homeTabBar, animated: true)
        })
    }
    
    private func showLoginScreeen() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5, execute: {
            self.navigationController?.pushViewController(ViewControllerFactory.signUpPhone, animated: true)
        })
    }
}
