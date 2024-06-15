//
//  ProfileCreationBirthdayViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 04/01/24.
//

import UIKit

class ProfileCreationBirthdayViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var heightConstraint: NSLayoutConstraint!
    
    var model: SignUpViewModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        registerUser()
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension ProfileCreationBirthdayViewController {
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        textField.delegate = self
        textField.layer.cornerRadius = 25
        textField.layer.masksToBounds = true
        textField.keyboardType = .phonePad
        heightConstraint.constant = 50
        continueButton.layer.cornerRadius = 20
        titleLabel.text = NSLocalizedString("signUpProfileCreationBirthdayTitle", comment: "")
        textField.placeholder = NSLocalizedString("signUpProfileCreationBirthdayPlaceholder", comment: "")
        continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
        backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
    }
    
    private func registerUser() {
        guard let uid = model?.firebaseManager.auth.currentUser?.uid else { return }
        guard let birthDay = textField.text else { return }
        self.model?.saveDataToModelAndUserDefaults(value: birthDay, forKey: .birthDay, completion: { success in
            if success {
                self.model?.firebaseManager.addMobileUserDataIntoFirestore(uid: uid, completion: { success, error in
                    if success {
                        self.model?.credentialsManager.userComesFromSignUp = true
                        self.navigationController?.pushViewController(ViewControllerFactory.profileCreationPhoto, animated: true)
                    } else {
                        self.showSimpleErrorAlert(title: "Error", message: NSLocalizedString("alertErrorOnSingUpUser", comment: ""), buttonTitle: "Ok")
                    }
                })
            }
        })
    }
}

extension ProfileCreationBirthdayViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if (textField.text?.count == 2) || (textField.text?.count == 5) {
            if !(string == "") {
                textField.text = (textField.text)! + "/"
            }
        }
        return !(textField.text!.count > 7 && (string.count ) > range.length)
    }
}
