//
//  GenericErrorWhiteModalViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import UIKit

typealias UMHErrorVoidAction = (() -> Void)

protocol GenericErrorWhiteModalDelegate: AnyObject {
    func tryAgainButtonTapped(_ viewController: GenericErrorWhiteModalViewController)
    func supportContactAction(_ viewcontroller: GenericErrorWhiteModalViewController)
}

enum ErrorwhiteModalType {
    case modalErrorFaill, accountNotFound
}

class GenericErrorWhiteModalViewController: UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subTitleLabel: UILabel!
    @IBOutlet weak var tryAgainButton: UIButton!
    @IBOutlet weak var errorImageView: UIImageView!
    @IBOutlet weak var buttonsStack: UIStackView!
    @IBOutlet weak var supportContact: UIButton!
    @IBOutlet weak var backgroundImageView: UIView!
    
    var type: ErrorwhiteModalType = .modalErrorFaill
    weak var delegate: GenericErrorWhiteModalDelegate?
    var mainAction: UMHErrorVoidAction?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupModal()
    }
    
    @IBAction func tryAgainButton(_ sender: Any) {
        guard mainAction != nil else {
            delegate?.tryAgainButtonTapped(self)
            return
        }
        dismiss(animated: true) { [weak self] in
            self?.mainAction?()
        }
    }
    
    @IBAction func supportContactAction(_ sender: Any) {
        guard mainAction != nil else {
            delegate?.supportContactAction(self)
            return
        }
        dismiss(animated: true) { [weak self] in
            self?.mainAction?()
        }
    }
}

extension GenericErrorWhiteModalViewController {
    private func setupUI() {
        errorImageView.backgroundColor = UIColor(fromHex: "#273B80")
        errorImageView.contentMode = .center
        errorImageView.backgroundColor = .clear
        view.backgroundColor = UIColor(fromHex: "#273B80")
        backgroundImageView.backgroundColor = .clear
    }
    
    private func setupModal() {
        tryAgainButton.layer.cornerRadius = 20
        switch type {
        case .modalErrorFaill:
            titleLabel.text = NSLocalizedString("signUpErrorTitle", comment: "").localized
            subTitleLabel.text = NSLocalizedString("signUpErrorSubTitle", comment: "").localized
            tryAgainButton.setTitle(NSLocalizedString("tryAgainButton", comment: "").localized, for: .normal)
            errorImageView.image = UIImage(named: "genericerrorImageHe")
            supportContact.isHidden = true
        case .accountNotFound:
            titleLabel.text = NSLocalizedString("searchAccountAccountNoResultsTitle", comment: "")
            subTitleLabel.text = NSLocalizedString("searchAccountAccountNoResultsMessage", comment: "")
            errorImageView.image = UIImage(named: "SignUpError")
            tryAgainButton.setTitle(NSLocalizedString("tryAgainButton", comment: "").localized, for: .normal)
            supportContact.setTitle(NSLocalizedString("supportContact", comment: ""), for: .normal)
            supportContact.isHidden = false
        }
    }
}
