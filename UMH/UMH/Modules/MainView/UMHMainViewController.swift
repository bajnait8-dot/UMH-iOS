//
//  ViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit
import Lottie

class UMHMainViewController: UIViewController {
    
    @IBOutlet var mainView: UIView!
    @IBOutlet weak var animationView: LottieAnimationView!
    
    private var model = MainViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        model.firebaseManager.startListeningAuthState()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
//        mainConfiguration()
        redirectToTests()
    }
}

extension UMHMainViewController {
    private func setupUI() {
        animationView?.backgroundColor = .clear
        animationView?.loopMode = .loop
        animationView?.animationSpeed = 0.5
        animationView?.contentMode = .scaleAspectFit
        animationView?.play()
    }
    
    private func redirectToTests() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.navigationController?.pushViewController(ViewControllerFactory.profileCreationBirthDay, animated: true)
        }
    }
    
    private func mainConfiguration() {
        if InternetConnection.isReachable() {
            if !UserDefaults.standard.bool(forKey: Constants.UserDefaultsKeys.languageSwitcherShow) {
                UserDefaults.standard.set(true, forKey: Constants.UserDefaultsKeys.languageSwitcherShow)
                showLanguageSelection()
            } else {
                if model.firebaseManager.isLoggedIn {
                    showHome()
                } else {
                    showOnboarding()
                }
            }
        } else {
            if !UserDefaults.standard.bool(forKey: Constants.UserDefaultsKeys.languageSwitcherShow) {
                UserDefaults.standard.set(true, forKey: Constants.UserDefaultsKeys.languageSwitcherShow)
                showLanguageSelection()
            } else {
                noInternet()
            }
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
            self.navigationController?.pushViewController(ViewControllerFactory.homeTabBar(), animated: true)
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
