//
//  LegacyContactNameViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 26/06/24.
//

import UIKit

enum LegacyContactScreenType {
    case name, birthday, mail, phone, pin
}

class LegacyContactGenericViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var elementTextField: UMHCustomTextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var secondTitleLabel: UILabel!
    @IBOutlet weak var secondElementTextField: UMHCustomTextField!
    @IBOutlet weak var backButton: UIButton!
    
    var type: LegacyContactScreenType = .mail
    var viewModel: ProfileMainViewModel?
    var legacyContactData = LegacyContactData()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        elementTextField.delegate = self
        secondElementTextField.delegate = self
        updateButtonState()
        
        elementTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        secondElementTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configureFields()
    }
    
    
    @IBAction func continueButtonAction(_ sender: Any) {
        continueAction()
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension LegacyContactGenericViewController {
    private func setupUI() {
        continueButton.layer.cornerRadius = 20
        backButton.setTitleColor(UIColor(fromHex: "#273B80"), for: .normal)
        switch type {
        case .name:
            backButton.isHidden = true
            secondTitleLabel.isHidden = true
            secondElementTextField.isHidden = true
            titleLabel.text = NSLocalizedString("legacyFullnameTitle", comment: "").localized
            elementTextField.placeholder = NSLocalizedString("legacyFullnamePlaceHolder", comment: "")
            continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            imageView.image = UIImage(named: "fullNameAsset")
            elementTextField.keyboardType = .asciiCapable
            elementTextField.isUserInteractionEnabled = true
        case .birthday:
            backButton.isHidden = false
            secondTitleLabel.isHidden = true
            secondElementTextField.isHidden = true
            titleLabel.text = NSLocalizedString("signUpProfileCreationBirthdayTitle", comment: "").localized
            elementTextField.placeholder = NSLocalizedString("signUpProfileCreationBirthdayPlaceholder", comment: "")
            continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            imageView.image = UIImage(named: "signupBirthDayAccountCreation")
        case .mail:
            backButton.isHidden = false
            secondTitleLabel.isHidden = true
            secondElementTextField.isHidden = true
            titleLabel.text = NSLocalizedString("legacyMailTitle", comment: "").localized
            elementTextField.placeholder = NSLocalizedString("legacyMailPlaceHolder", comment: "")
            continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            imageView.image = UIImage(named: "emailSignUp")
            
            elementTextField.keyboardType = .emailAddress
        case .phone:
            backButton.isHidden = false
            secondTitleLabel.isHidden = true
            secondElementTextField.isHidden = true
            
            titleLabel.text = NSLocalizedString("legacyPhone", comment: "").localized
            elementTextField.placeholder = NSLocalizedString("legacyPhonePlaceHolder", comment: "")
            continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            imageView.image = UIImage(named: "signUpPhoneOfici")
            
            elementTextField.keyboardType = .phonePad
        case .pin:
            backButton.isHidden = false
            secondTitleLabel.isHidden = false
            secondElementTextField.isHidden = false
            titleLabel.text = NSLocalizedString("legacyPIN", comment: "").localized
            elementTextField.placeholder = NSLocalizedString("legacyPNPlaceHolder", comment: "")
            secondTitleLabel.text = NSLocalizedString("legacyPINConfirmation", comment: "")
            secondElementTextField.placeholder = NSLocalizedString("legacyPNPlaceHolder", comment: "")
            continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            imageView.image = UIImage(named: "signUpPasswordOficla")
            
            elementTextField.isSecureTextEntry = true
            elementTextField.keyboardType = .decimalPad
            secondElementTextField.isSecureTextEntry = true
            secondElementTextField.keyboardType = .decimalPad
        }
    }
    
    private func configureFields() {
        switch type {
        case .name:
            elementTextField.text = legacyContactData.legacyFullName
        case .birthday:
            elementTextField.text = legacyContactData.birthday
        case .mail:
            elementTextField.text = legacyContactData.legacyEmail
        case .phone:
            elementTextField.text = legacyContactData.legacyPhone
        case .pin:
            elementTextField.text = legacyContactData.legacyPIN
        }
    }
    
    private func continueAction() {
        updateLegacyContactData()
        if type == .pin {
            guard let fullName = legacyContactData.legacyFullName else { return }
            guard let birthDay = legacyContactData.birthday else { return }
            guard let email = legacyContactData.legacyEmail else { return }
            guard let phone = legacyContactData.legacyPhone else { return }
            guard let pin = legacyContactData.legacyPIN else { return }
            let formattedPhone = formatPhoneNumber(phone)
            showLoader()
            viewModel?.addNewLegacyContact(legacyFullName: fullName, legacyBirthDay: birthDay, legacyEmail: email, legacyPIN: pin, legacyPhone: formattedPhone, completion: { error in
                DispatchQueue.main.async {
                    self.hideLoader()
                    if let error = error {
                        self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                    } else {
                        let vc = ViewControllerFactory.genericSuccessWhiteModal(type: .importantContactCreated, delegate: self)
                        self.navigationController?.pushViewController(vc, animated: true)
                    }
                }
            })
        } else {
            let nextViewController = ViewControllerFactory.legacyContactFlow(type: getNextType(), legacyContactData: legacyContactData)
            self.navigationController?.pushViewController(nextViewController, animated: true)
        }
    }
    
    private func formatPhoneNumber(_ phoneNumber: String) -> String {
        if !phoneNumber.hasPrefix("+1") {
            return "+1" + phoneNumber
        }
        return phoneNumber
    }
    
    private func getNextType() -> LegacyContactScreenType {
        switch type {
        case .name:
            return .birthday
        case .birthday:
            return .mail
        case .mail:
            return .phone
        case .phone:
            return .pin
        case .pin:
            return .pin
        }
    }
    
    private func updateLegacyContactData() {
        switch type {
        case .name:
            legacyContactData.legacyFullName = elementTextField.text
        case .birthday:
            legacyContactData.birthday = elementTextField.text
        case .mail:
            legacyContactData.legacyEmail = elementTextField.text
        case .phone:
            legacyContactData.legacyPhone = elementTextField.text
        case .pin:
            legacyContactData.legacyPIN = elementTextField.text
        }
    }
    
    private func buttonHasEnabled() -> Bool {
        if type == .pin {
            guard let pinText = elementTextField.text, let confirmPinText = secondElementTextField.text else {
                return false
            }
            return pinText == confirmPinText && pinText.count == 4
        } else {
            return !(elementTextField.text?.isEmpty ?? true)
        }
    }
    
    private func updateButtonState() {
        let isEnabled = buttonHasEnabled()
        continueButton.isEnabled = isEnabled
        if isEnabled {
            continueButton.backgroundColor = UIColor(fromHex: "#273B80")
            continueButton.setTitleColor(UIColor(fromHex: "#E1E8FB"), for: .normal)
        } else {
            continueButton.backgroundColor = UIColor(fromHex: "#E1E8FB")
            continueButton.setTitleColor(UIColor(fromHex: "#273B80"), for: .normal)
        }
    }
    
    @objc private func textFieldDidChange(_ textField: UITextField) {
        updateButtonState()
    }
}

extension LegacyContactGenericViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        switch type {
        case .birthday:
            let currentText = textField.text ?? ""
            guard let range = Range(range, in: currentText) else { return false }
            let newText = currentText.replacingCharacters(in: range, with: string)
            let cleanedText = newText.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
            if cleanedText.count > 8 {
                return false
            }
            var formattedText = ""
            for (index, char) in cleanedText.enumerated() {
                if index == 2 || index == 4 {
                    formattedText.append("/")
                }
                formattedText.append(char)
            }

            textField.text = formattedText
            return false
        case .pin:
            guard let text = textField.text else { return true }
            let newLength = text.count + string.count - range.length
            return newLength <= 4 && string.rangeOfCharacter(from: CharacterSet.decimalDigits.inverted) == nil
        case .phone:
            let currentText = textField.text ?? ""
            guard let range = Range(range, in: currentText) else { return false }
            let newText = currentText.replacingCharacters(in: range, with: string)
            return newText.count <= 10 && newText.rangeOfCharacter(from: CharacterSet.decimalDigits.inverted) == nil
        default:
            return true
        }
    }
    
    func textFieldDidChangeSelection(_ textField: UITextField) {
        updateButtonState()
    }
}

extension LegacyContactGenericViewController: GenericSuccessWhiteModalDelegate {
    func continueButton(_ viewController: GenericSuccessWhiteModalViewController) {
        if let viewControllers = navigationController?.viewControllers {
            for viewController in viewControllers {
                if let viewControllerB = viewController as? HomeTabBarViewController {
                    navigationController?.popToViewController(viewControllerB, animated: true)
                    break
                }
            }
        }
    }
    
    func laterButton(_ viewController: GenericSuccessWhiteModalViewController) {
        // Do anything
    }
}
