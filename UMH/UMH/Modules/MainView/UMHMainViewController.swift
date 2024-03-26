//
//  ViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit
import Lottie

class UMHMainViewController: UIViewController {
    
    private var model = MainViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        mainConfiguration()
    }
}

extension UMHMainViewController {
    private func setupUI() {
        
    }
    
    private func mainConfiguration() {
        if InternetConnection.isReachable() {
            if !UserDefaults.standard.bool(forKey: Constants.UserDefaultsKeys.languageSwitcherShow) {
                UserDefaults.standard.set(true, forKey: Constants.UserDefaultsKeys.languageSwitcherShow)
                showLanguageSelection()
            } else {
                model.firebaseManager.auth.addStateDidChangeListener() { auth, user in
                    if auth.currentUser?.uid != nil {
                        self.showHome()
                    } else {
                        self.showOnboarding()
                    }
                }
            }
        } else {
            noInternet()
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
    
    private func noInternet() {
        let vc = ViewControllerFactory.genericWhiteModal(type: .noInternet)
        vc.delegate = self
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension UMHMainViewController: GenericWhiteModalDelegate {
    func continueButton(_ viewController: GenericWhiteModalViewController) {
        if !InternetConnection.isReachable() {
            self.navigationController?.pushViewController(ViewControllerFactory.pinVerificatorForOnlineMode, animated: true)
        } else {
            self.navigationController?.popToRootViewController(animated: true)
        }
    }
}
