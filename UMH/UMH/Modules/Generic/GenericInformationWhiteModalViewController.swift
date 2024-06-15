//
//  SignUpBiometricsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import UIKit
import LocalAuthentication

typealias UMHGenericInformationModalsAction = (() -> Void)

protocol GenericInformationWhiteModalDelegate: AnyObject {
    func didTapContinueButton (_ viewController: GenericInformationWhiteModalViewController)
    func didTapLaterButton(_ viewController: GenericInformationWhiteModalViewController)
}

enum GenericInformationWhiteModalType {
    case biometricsModal, welcomeCreateYourProfile
}

class GenericInformationWhiteModalViewController: UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var stackView: UIStackView!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var notNowButton: UIButton!
    
    private let biometricManager = BiometricAuthenticationManager.shared
    var type: GenericInformationWhiteModalType = .biometricsModal
    var mainAction: UMHGenericInformationModalsAction?
    weak var delegate: GenericInformationWhiteModalDelegate?
    
    // Private models
    private var signUpModel: SignUpViewModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        switch type {
        case .biometricsModal:
            biometricManager.authenticateWithBiometrics { success, message in
                if success {
                    CredentialManager.shared.isBiometricsEnabled = true
                    if success {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: {
                            self.showActionableSuccessModal(type: .signUpSuccess, action: {
                                self.navigationController?.pushViewController(ViewControllerFactory.nameProfileCreation, animated: true)
                            })
                        })
                    } else {
                        self.showSimpleErrorAlert(title: "Error", message: NSLocalizedString("alertErrorOnSingUpUser", comment: ""), buttonTitle: "Ok")
                    }
                } else {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        self.showActionableErrorModal(type: .modalErrorFaill, action: {
                            self.navigationController?.dismiss(animated: true)
                        })
                    }
                }
            }
        case .welcomeCreateYourProfile:
            // MARK: - Define welcome action
            break
        }
    }
    
    @IBAction func notNowAction(_ sender: Any) {
        switch type {
        case .biometricsModal:
            CredentialManager.shared.isBiometricsEnabled = true
            self.navigationController?.popToRootViewController(animated: true)
        case .welcomeCreateYourProfile:
            self.navigationController?.popToRootViewController(animated: true)
        }
    }
}

extension GenericInformationWhiteModalViewController {
    private func setupUI() {
        switch type {
        case .biometricsModal:
            imageView.isHidden = true
            continueButton.layer.cornerRadius = 20
            titleLabel.text = NSLocalizedString("signUpBiometricsTitle", comment: "").localized
            subtitleLabel.text = NSLocalizedString("signUpBiometricsSubTitle", comment: "").localized
            continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            notNowButton.setTitle(NSLocalizedString("afterButton", comment: "").localized, for: .normal)
        case .welcomeCreateYourProfile:
            imageView.isHidden = false
            imageView.image = UIImage(named: "unlockMyHeart")
            continueButton.layer.cornerRadius = 20
            titleLabel.text = NSLocalizedString("welcomeCreateYourProfileWhiteModalTitle", comment: "").localized
            subtitleLabel.text = NSLocalizedString("welcomeCreateYourProfileWhiteModalSubTitle", comment: "").localized
            continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            notNowButton.isHidden = true
        }
    }
}

// MARK: - Check if this are valid
extension GenericInformationWhiteModalViewController: GenericErrorWhiteModalDelegate {
    func supportContactAction(_ viewcontroller: GenericErrorWhiteModalViewController) {
        // Do something here
    }
    
    func tryAgainButtonTapped(_ viewController: GenericErrorWhiteModalViewController) {
        // Do something here
    }
}

extension GenericInformationWhiteModalViewController: GenericSuccessWhiteModalDelegate {
    func continueButton(_ viewController: GenericSuccessWhiteModalViewController) {
        // Do something
    }
    
    func laterButton(_ viewController: GenericSuccessWhiteModalViewController) {
        // Do something
    }
}
