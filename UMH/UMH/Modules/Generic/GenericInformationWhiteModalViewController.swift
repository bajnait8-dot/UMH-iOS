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
    case biometricsModal, welcomeCreateYourProfile, pinProviderCreationLegacyContact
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
        case .pinProviderCreationLegacyContact:
            self.navigationController?.pushViewController(ViewControllerFactory.legacyContactFlow(type: .name, legacyContactData: LegacyContactData()), animated: true)
        }
    }
    
    @IBAction func notNowAction(_ sender: Any) {
        switch type {
        case .biometricsModal:
            CredentialManager.shared.isBiometricsEnabled = true
            self.navigationController?.popToRootViewController(animated: true)
        case .welcomeCreateYourProfile:
            self.navigationController?.popToRootViewController(animated: true)
        case .pinProviderCreationLegacyContact:
            break
        }
    }
}

extension GenericInformationWhiteModalViewController {
    private func setupUI() {
        continueButton.layer.cornerRadius = 20
        continueButton.backgroundColor = UIColor(fromHex: "#ADC4E8")
        continueButton.setTitleColor(UIColor(fromHex: "#273B80"), for: .normal)
        switch type {
        case .biometricsModal:
            imageView.isHidden = true
            titleLabel.text = NSLocalizedString("signUpBiometricsTitle", comment: "").localized
            subtitleLabel.text = NSLocalizedString("signUpBiometricsSubTitle", comment: "").localized
            continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            notNowButton.setTitle(NSLocalizedString("afterButton", comment: "").localized, for: .normal)
        case .welcomeCreateYourProfile:
            imageView.isHidden = false
            imageView.image = UIImage(named: "unlockMyHeart")
            titleLabel.text = NSLocalizedString("welcomeCreateYourProfileWhiteModalTitle", comment: "").localized
            subtitleLabel.text = NSLocalizedString("welcomeCreateYourProfileWhiteModalSubTitle", comment: "").localized
            continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            notNowButton.isHidden = true
        case .pinProviderCreationLegacyContact:
            notNowButton.isHidden = true
            imageView.isHidden = false
            imageView.image = UIImage(named: "logoCompleteWhite")
            titleLabel.isHidden = true
            subtitleLabel.text = NSLocalizedString("genericModalCreateLegacyContactMessage", comment: "").localized
            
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
