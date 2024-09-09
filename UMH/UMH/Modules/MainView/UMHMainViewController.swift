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
    private let networkManager = NetworkManager.shared
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        model.firebaseManager.startListeningAuthState()
        NotificationCenter.default.addObserver(self, selector: #selector(connectionStatusChanged(_:)), name: .connectionStatusChanged, object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        initialConfiguration()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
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
    
    // Just initial configuration in order to get the session API Token and fetching the information list for family tree
    private func initialConfiguration() {
        // MARK: - Manual adding id to user
        model.setInitialValueForInternalFamilyTree(value: 10)
        getAPIToken { result in
            switch result {
            case .success(_):
                self.model.fetchFamilyTree(completion: { error in
                    DispatchQueue.main.async {
                        if let error = error {
                            print(error)
                        } else {
                            UMHData.configurationToParsiFamilyMembersResponsengJSON(filename: "UMHFamilyTree")
                        }
                    }
                })
            case .failure(_):
                break
            }
        }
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
    
    private func getAPIToken(completion: @escaping (Result<String, Error>) -> Void) {
        if InternetConnection.shared.connectionAvailable {
            UserDefaults.standard.removeObject(forKey: Constants.UserDefaultsKeys.bearerToken)
            let headers = [Constants.APIEnvironment.APIValuesHeaders.headerOCPMSubscriptionKey: Constants.APIEnvironment.Secrets.oocpmSubscriptionKey]
            model.networkManager.genericRequestToEndpoint(endpoint: .newToken, method: .GET, headers: headers, body: nil, modelResponseType: TokenResponse.self, success: { tokenResponse in
                guard let authorization = tokenResponse.authorization, !authorization.isEmpty else {
                    completion(.failure(NSError(domain: "EmptyAuthorization", code: -1, userInfo: [NSLocalizedDescriptionKey: "Authorization token is empty."])))
                    return
                }
                
                UserDefaults.standard.set(authorization, forKey: Constants.UserDefaultsKeys.bearerToken)
                UserDefaults.standard.synchronize()
                CredentialManager.shared.bearerToken = authorization
                completion(.success(authorization))
            }, failure: { error in
                completion(.failure(error))
            })
        } else {
            completion(.failure(NSError(domain: "NoInternetConnection", code: -1009, userInfo: [NSLocalizedDescriptionKey: "No internet connection available."])))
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
