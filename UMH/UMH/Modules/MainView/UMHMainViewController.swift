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
    private var noInternetViewController: GenericSuccessWhiteModalViewController?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        model.firebaseManager.startListeningAuthState()
        // Listen for connection status changes
        NotificationCenter.default.addObserver(self, selector: #selector(connectionStatusChanged(_:)), name: .connectionStatusChanged, object: nil)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Start main configuration after a delay to allow the view to appear
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.mainConfiguration()
        }
    }
    
    deinit {
        // Remove observer on deinit
        NotificationCenter.default.removeObserver(self, name: .connectionStatusChanged, object: nil)
    }
}

// Initial setup method
extension UMHMainViewController {
    private func setupUI() {
        animationView?.backgroundColor = .clear
        animationView?.loopMode = .loop
        animationView?.animationSpeed = 0.5
        animationView?.contentMode = .scaleAspectFit
        animationView?.play()
    }
    
    // Method to handle connection status changes
    @objc private func connectionStatusChanged(_ notification: Notification) {
        if let isConnected = notification.object as? Bool {
            if isConnected {
                // If connected, check login status and show appropriate screen
                if model.firebaseManager.isLoggedIn {
                    showHome()
                } else {
                    showOnboarding()
                }
            } else {
                // If not connected, show no internet view
                showNoInternet()
            }
        }
    }
    
    // Main configuration based on connection status and login status
    private func mainConfiguration() {
        if InternetConnection.shared.connectionAvailable {
            if model.firebaseManager.isLoggedIn {
                showHome()
            } else {
                showOnboarding()
            }
        } else {
            showNoInternet()
        }
    }
    
    // Show onboarding screen
    private func showOnboarding() {
        // Check if language switcher has been shown
        if !UserDefaults.standard.bool(forKey: Constants.UserDefaultsKeys.languageSwitcherShow) {
            self.navigationController?.pushViewController(ViewControllerFactory.languageSwitcher, animated: true)
        } else {
            // Push onboarding screen
            self.navigationController?.pushViewController(ViewControllerFactory.onboarding, animated: true)
        }
    }
    
    // Show home screen
    private func showHome() {
        self.navigationController?.pushViewController(ViewControllerFactory.homeTabBar(), animated: true)
    }
    
    // Show no internet view
    private func showNoInternet() {
        // Show no internet view if not already presented
        if noInternetViewController == nil {
            let vc = ViewControllerFactory.genericSuccessWhiteModal(type: .noInternet, delegate: self)
            noInternetViewController = vc
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

extension UMHMainViewController: GenericSuccessWhiteModalDelegate {
    func continueButton(_ viewController: GenericSuccessWhiteModalViewController) {
        // Handle continue button action based on internet connection status
        if InternetConnection.shared.connectionAvailable {
            // If internet is available, go back to root view controller
            self.navigationController?.popToRootViewController(animated: true)
        } else {
            // If no internet, show PIN verification screen for offline mode
            self.navigationController?.pushViewController(ViewControllerFactory.pinVerificatorForOnlineMode, animated: true)
        }
    }
    
    func laterButton(_ viewController: GenericSuccessWhiteModalViewController) {
        // Do anything
    }
}
