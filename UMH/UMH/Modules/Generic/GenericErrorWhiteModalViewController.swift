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
}

enum ErrorwhiteModalType {
    case modalErrorFaill
}

class GenericErrorWhiteModalViewController: UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subTitleLabel: UILabel!
    @IBOutlet weak var tryAgainButton: UIButton!
    @IBOutlet weak var errorImageView: UIImageView!
    
    var type: ErrorwhiteModalType = .modalErrorFaill
    weak var delegate: GenericErrorWhiteModalDelegate?
    var mainAction: UMHErrorVoidAction?
    
    override func viewDidLoad() {
        super.viewDidLoad()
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
}

extension GenericErrorWhiteModalViewController {
    private func setupModal() {
        tryAgainButton.layer.cornerRadius = 20
        switch type {
        case .modalErrorFaill:
            titleLabel.text = NSLocalizedString("signUpErrorTitle", comment: "").localized
            subTitleLabel.text = NSLocalizedString("signUpErrorSubTitle", comment: "").localized
            tryAgainButton.setTitle(NSLocalizedString("tryAgainButton", comment: "").localized, for: .normal)
            errorImageView.image = UIImage(named: "SignUpError")
        }
    }
}
