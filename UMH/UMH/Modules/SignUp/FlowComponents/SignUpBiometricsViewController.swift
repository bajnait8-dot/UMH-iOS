//
//  SignUpBiometricsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import UIKit
import LocalAuthentication

class SignUpBiometricsViewController: UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var notNowButton: UIButton!
    
    private let biometricManager = BiometricAuthenticationManager.shared
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        biometricManager.authenticateWithBiometrics { success, message in
            if success {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.showActionableSuccessModal(type: .signUpSuccess, action: {
                        self.navigationController?.dismiss(animated: true)
                    })
                }
            } else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.showActionableErrorModal(type: .modalErrorFaill, action: {
                        self.navigationController?.dismiss(animated: true)
                    })
                }
            }
        }
    }
    
    @IBAction func notNowAction(_ sender: Any) {
        
    }
}

extension SignUpBiometricsViewController {
    private func setupUI() {
        continueButton.layer.cornerRadius = 20
        titleLabel.text = NSLocalizedString("signUpBiometricsTitle", comment: "").localized
        subtitleLabel.text = NSLocalizedString("signUpBiometricsSubTitle", comment: "").localized
        continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
        notNowButton.setTitle(NSLocalizedString("afterButton", comment: "").localized, for: .normal)
    }
}

extension SignUpBiometricsViewController: GenericErrorWhiteModalDelegate {
    func tryAgainButtonTapped(_ viewController: GenericErrorWhiteModalViewController) {
        // Do something here
    }
}

extension SignUpBiometricsViewController: GenericSuccessWhiteModalDelegate {
    func continueButton(_ viewController: GenericSuccessWhiteModalViewController) {
        // Do something
    }
}
