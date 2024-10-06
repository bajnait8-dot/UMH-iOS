//
//  GenericWhiteModalViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import UIKit

typealias UHMGenericVoidAction = (() -> Void)

protocol GenericWhiteModalDelegate: AnyObject {
    func continueButton(_ viewController: GenericWhiteModalViewController)
}

enum GenericWhiteModalType {
    case noInternet, searchFamiliarAccount, signUserToAccessAtYourInformation
}

class GenericWhiteModalViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var continueButton: UIButton!
    
    var type: GenericWhiteModalType = .noInternet
    weak var delegate: GenericWhiteModalDelegate?
    var mainAction: UHMGenericVoidAction?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupModal()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        guard mainAction != nil else {
            delegate?.continueButton(self)
            return
        }
        dismiss(animated: true) { [weak self] in
            self?.mainAction?()
        }
    }
}

extension GenericWhiteModalViewController {
    private func setupModal() {
        continueButton.layer.cornerRadius = 20
        switch type {
        case .noInternet:
            titleLabel.text = NSLocalizedString("genericNoInternetModalTitle", comment: "").localized
            descriptionLabel.text = NSLocalizedString("genericNoInternetModalSubTitle", comment: "").localized
            continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            imageView.image = UIImage(named: "sandClock")
        case .searchFamiliarAccount:
            titleLabel.text = NSLocalizedString("searchFamiliarAccountTitle", comment: "").localized
            titleLabel.textColor = UIColor(fromHex: "#273B80")
            descriptionLabel.text = NSLocalizedString("searchFamiliarAccountSubTitle", comment: "").localized
            descriptionLabel.textColor = UIColor(fromHex: "#273B80")
            continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            imageView.image = UIImage(named: "searchForLovedAccount")
            imageView.contentMode = .scaleAspectFit
        case .signUserToAccessAtYourInformation:
            titleLabel.text = NSLocalizedString("signToUserAtYourAccount", comment: "").localized
            descriptionLabel.isHidden = true
            continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
            imageView.image = UIImage(named: "sandClock")
        }
    }
}
