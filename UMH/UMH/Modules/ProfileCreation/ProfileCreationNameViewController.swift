//
//  ProfileCreationNameViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 04/01/24.
//

import UIKit

class ProfileCreationNameViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var superiorLabel: UILabel!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var heightConstraint: NSLayoutConstraint!
    
    var model: SignUpViewModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        registerUser()
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.dismiss(animated: true)
    }
}

extension ProfileCreationNameViewController {
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        textField.layer.cornerRadius = 25
        textField.layer.masksToBounds = true
        textField.keyboardType = .default
        heightConstraint.constant = 50
        continueButton.layer.cornerRadius = 20
        superiorLabel.text = NSLocalizedString("signUpProfileCreationNameTitle", comment: "")
        textField.placeholder = NSLocalizedString("signUpProfileCreationNamePlaceholder", comment: "")
        imageView.image = UIImage(named: "SignUpName")
        continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
        backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
    }
    
    private func registerUser() {
        guard let name = textField.text else { return }
        guard let uid = model?.firebaseManager.auth.currentUser?.uid else { return }
        self.model?.saveDataToModelAndUserDefaults(value: name, forKey: .name, completion: { success in
            if success {
                self.navigationController?.pushViewController(ViewControllerFactory.profileCreationBirthDay, animated: true)
            } else {
                self.showSimpleErrorAlert(title: "Success", message: NSLocalizedString("alertErrorOnSingUpUser", comment: ""), buttonTitle: "Ok")
            }
        })
    }
}
