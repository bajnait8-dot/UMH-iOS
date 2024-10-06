//
//  GenericSuccessWhiteModalViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import UIKit

typealias UHMSuccessVoidAction = (() -> Void)
typealias UMHLaterVoidAction = (() -> Void)

protocol GenericSuccessWhiteModalDelegate: AnyObject {
    func continueButton(_ viewController: GenericSuccessWhiteModalViewController)
    func laterButton(_ viewController: GenericSuccessWhiteModalViewController)
}

enum SuccessWhiteModalType {
    case signUpSuccess, accountCanAccessToYourInformation
    case accountFoundAfterCheckAccountExistence
    case activateBiometrics
    case noInternet
    case resetPasswordEmailSended
    
    // MARK: - prod cases
    case importantContactCreated, pinCreated, accountFound, profileCreated, accountWelcome, limitedAccess
}

class GenericSuccessWhiteModalViewController: UIViewController {
    
    @IBOutlet weak var backgroundView: UIView!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subTitleLabel: UILabel!
    @IBOutlet weak var continueButtonOutlet: UIButton!
    @IBOutlet weak var laterButton: UIButton!
    
    var type: SuccessWhiteModalType = .signUpSuccess
    weak var delegate: GenericSuccessWhiteModalDelegate?
    var mainAction: UHMSuccessVoidAction?
    var laterAction: UMHLaterVoidAction?
    var userName: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupModal()
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        guard mainAction != nil else {
            delegate?.continueButton(self)
            return
        }
        dismiss(animated: true) { [weak self] in
            self?.mainAction?()
        }
    }
    
    @IBAction func laterAction(_ sender: Any) {
        guard laterAction != nil else {
            delegate?.laterButton(self)
            return
        }
        dismiss(animated: true) { [weak self] in
            self?.laterAction?()
        }
    }
}

extension GenericSuccessWhiteModalViewController {
    private func setupUI() {
//        imageView.roundCorners([.bottomLeft, .bottomRight], radius: 20)
        backgroundView.backgroundColor = UIColor.white
        imageView.contentMode = .scaleAspectFill
    }
    
    private func setupModal() {
        continueButtonOutlet.isHidden = false
        laterButton.isHidden = true
        continueButtonOutlet.layer.cornerRadius = 20
        backgroundView.backgroundColor = UIColor(hex: "#273B80")
        switch type {
        case .signUpSuccess:
            titleLabel.text = NSLocalizedString("signUpSuccessTitle", comment: "").localized
            subTitleLabel.text = NSLocalizedString("signUpSuccessSubTitle", comment: "").localized
            continueButtonOutlet.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            imageView.image = UIImage(named: "checkCreatedAccount")
            laterButton.isHidden = false
        case .accountFound:
            titleLabel.text = NSLocalizedString("signUpSuccessTitle", comment: "").localized
            subTitleLabel.text = NSLocalizedString("signUpSuccessSubTitle", comment: "").localized
            continueButtonOutlet.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            imageView.image = UIImage(named: "SignUpSuccess")
        case .accountWelcome:
            titleLabel.text = "\(NSLocalizedString("welcomeWhiteModalSuccessTitle", comment: "").localized) \(userName)!"
            subTitleLabel.text = NSLocalizedString("welcomeWhiteModalSuccessSubTitle", comment: "").localized
            continueButtonOutlet.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            continueButtonOutlet.isHidden = false
            imageView.image = UIImage(named: "newWelcome")
            imageView.contentMode = .center
            backgroundView.backgroundColor = UIColor(hex: "#273B80")
        case .accountCanAccessToYourInformation:
            titleLabel.text = NSLocalizedString("genericAccountCanAccessToYourInformationTitle", comment: "")
            subTitleLabel.text = NSLocalizedString("genericAccountCanAccessToYourInformationMessage", comment: "").localized
            imageView.image = UIImage(named: "SignUpSuccess")
        case .accountFoundAfterCheckAccountExistence:
            titleLabel.text = NSLocalizedString("searchAccountAccountFoundTitle", comment: "")
            subTitleLabel.text = NSLocalizedString("searchAccountAccountFoundMessage", comment: "")
            imageView.image = UIImage(named: "accountFound")
        case .activateBiometrics:
            laterButton.isHidden = false
            titleLabel.text = NSLocalizedString("signUpBiometricsTitle", comment: "").localized
            subTitleLabel.text = NSLocalizedString("signUpBiometricsSubTitle", comment: "").localized
            continueButtonOutlet.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            imageView.image = UIImage(named: "biometricActivation")
            laterButton.setTitle(NSLocalizedString("afterButton", comment: ""), for: .normal)
        case .noInternet:
            laterButton.isHidden = true
            titleLabel.text = NSLocalizedString("signUpBiometricsTitle", comment: "").localized
            subTitleLabel.text = NSLocalizedString("signUpBiometricsSubTitle", comment: "").localized
            continueButtonOutlet.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            imageView.image = UIImage(named: "noSignal")
            laterButton.setTitle(NSLocalizedString("afterButton", comment: ""), for: .normal)
            backgroundView.backgroundColor = UIColor(hex: "#273B80")
        case .resetPasswordEmailSended:
            laterButton.isHidden = true
            titleLabel.text = NSLocalizedString("genericResetPasswordSuccessTile", comment: "").localized
            subTitleLabel.text = NSLocalizedString("genericResetPasswordSuccessMessage", comment: "").localized
            continueButtonOutlet.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            imageView.image = UIImage(named: "passwordFinger")
        case .importantContactCreated:
            laterButton.isHidden = true
            titleLabel.text = NSLocalizedString("contactCreatedTitle", comment: "")
            subTitleLabel.text = NSLocalizedString("contactCreatedMessage", comment: "")
            continueButtonOutlet.setTitle(NSLocalizedString("contactCreatedButtonTitle", comment: ""), for: .normal)
            imageView.image = UIImage(named: "SignUpSuccess")
        case .pinCreated:
            laterButton.isHidden = true
            titleLabel.text = NSLocalizedString("pinCreationTitleModal", comment: "").localized
            subTitleLabel.text = NSLocalizedString("pinCreationMessage", comment: "").localized
            continueButtonOutlet.setTitle(NSLocalizedString("pinCreationButtonTitle", comment: "").localized, for: .normal)
            imageView.image = UIImage(named: "SignUpSuccess")
        case .profileCreated:
            laterButton.isHidden = true
            titleLabel.text = "\(NSLocalizedString("profileCreationModalSuccessTitle", comment: "").localized) \(userName)!"
            subTitleLabel.text = NSLocalizedString("profileCreationModalSuccessMessage", comment: "").localized
            continueButtonOutlet.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            continueButtonOutlet.isHidden = false
            imageView.image = UIImage(named: "passwordFinger")
        case .limitedAccess:
            laterButton.isHidden = true
            titleLabel.text = NSLocalizedString("genericLimitedAccessTitle", comment: "").localized
            subTitleLabel.text = NSLocalizedString("genericLimitedAccessMessage", comment: "").localized
            continueButtonOutlet.setTitle(NSLocalizedString("pinCreationButtonTitle", comment: "").localized, for: .normal)
            imageView.image = UIImage(named: "limitedAccess")
        }
    }
}
