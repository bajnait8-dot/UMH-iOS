//
//  GenericSuccessWhiteModalViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import UIKit

typealias UHMSuccessVoidAction = (() -> Void)

protocol GenericSuccessWhiteModalDelegate: AnyObject {
    func continueButton(_ viewController: GenericSuccessWhiteModalViewController)
}

enum SuccessWhiteModalType {
    case signUpSuccess, accountFound, accountWelcome, accountCanAccessToYourInformation, accountFoundAfterCheckAccountExistence
}

class GenericSuccessWhiteModalViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subTitleLabel: UILabel!
    @IBOutlet weak var continueButtonOutlet: UIButton!
    
    var type: SuccessWhiteModalType = .signUpSuccess
    weak var delegate: GenericSuccessWhiteModalDelegate?
    var mainAction: UHMSuccessVoidAction?
    var userName: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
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
}

extension GenericSuccessWhiteModalViewController {
    private func setupModal() {
        continueButtonOutlet.layer.cornerRadius = 20
        switch type {
        case .signUpSuccess:
            titleLabel.text = NSLocalizedString("signUpSuccessTitle", comment: "").localized
            subTitleLabel.text = NSLocalizedString("signUpSuccessSubTitle", comment: "").localized
            continueButtonOutlet.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            imageView.image = UIImage(named: "SignUpSuccess")
        case .accountFound:
            titleLabel.text = NSLocalizedString("signUpSuccessTitle", comment: "").localized
            subTitleLabel.text = NSLocalizedString("signUpSuccessSubTitle", comment: "").localized
            continueButtonOutlet.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            imageView.image = UIImage(named: "SignUpSuccess")
        case .accountWelcome:
            titleLabel.text = "\(NSLocalizedString("welcomeWhiteModalSuccessTitle", comment: "").localized) \(userName)!"
            subTitleLabel.text = NSLocalizedString("welcomeWhiteModalSuccessSubTitle", comment: "").localized
            continueButtonOutlet.isHidden = true
            imageView.image = UIImage(named: "SignUpSuccess")
        case .accountCanAccessToYourInformation:
            titleLabel.text = "\(NSLocalizedString("genericAccountCanAccessToYourInformationTitle", comment: "").localized) \(userName)!"
            subTitleLabel.text = NSLocalizedString("genericAccountCanAccessToYourInformationMessage", comment: "").localized
            imageView.image = UIImage(named: "SignUpSuccess")
        case .accountFoundAfterCheckAccountExistence:
            titleLabel.text = NSLocalizedString("searchAccountAccountFoundTitle", comment: "")
            subTitleLabel.text = NSLocalizedString("searchAccountAccountFoundMessage", comment: "")
            imageView.image = UIImage(named: "SignUpSuccess")
        }
    }
}
