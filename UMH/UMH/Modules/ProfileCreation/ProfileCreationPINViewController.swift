//
//  ProfileCreationPINViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 26/06/24.
//

import UIKit
import CoreData

enum PINCreationType {
    case ownPin
    case otherPersonPin
}

class ProfileCreationPINViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var firsthLabel: UILabel!
    @IBOutlet weak var firsthTextField: UMHCustomTextField!
    @IBOutlet weak var secondLabel: UILabel!
    @IBOutlet weak var secondTextField: UMHCustomTextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    var viewModel: ProfileMainViewModel?
    var type: PINCreationType = .ownPin
    private let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTextFieldDelegates()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        continueButtonAction()
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension ProfileCreationPINViewController {
    private func setupUI() {
        firsthTextField.isPasswordField = true
        firsthTextField.configureKeyboard(type: .numberPad)
        continueButton.layer.cornerRadius = 20
        continueButton.backgroundColor = UIColor(fromHex: "#E1E8FB")
        continueButton.setTitleColor(UIColor(fromHex: "#273B80"), for: .normal)
        continueButton.setTitle(NSLocalizedString("profileCreationPINContinueButton", comment: ""), for: .normal)
        backButton.setTitle(NSLocalizedString("profileCreationPINBackButton", comment: ""), for: .normal)
        firsthTextField.isSecureTextEntry = true
        secondTextField.isSecureTextEntry = true
        switch type {
        case .ownPin:
            firsthLabel.text = NSLocalizedString("profileCreationPINFCreateOwnPinTitle", comment: "")
            firsthTextField.placeholder = NSLocalizedString("profileCreationPINFCreateOwnPinPlaceHolder", comment: "")
            secondLabel.text = NSLocalizedString("profileCreationPINFCreateOwnPinConfirmationTitle", comment: "")
            secondTextField.placeholder = NSLocalizedString("profileCreationPINFCreateOwnPinConfirmationPlaceHolder", comment: "")
        case .otherPersonPin:
            firsthLabel.text = ""
        }
    }
    
    private func setupTextFieldDelegates() {
        firsthTextField.delegate = self
        secondTextField.delegate = self
        firsthTextField.keyboardType = .numberPad
        secondTextField.keyboardType = .numberPad
    }
    
    private func continueButtonAction() {
        self.showLoader()
        switch type {
        case .ownPin:
            guard let firstPin = firsthTextField.text, let secondPin = secondTextField.text else { return }
            if firstPin == secondPin {
                if let pinInt = Int64(secondPin) {
                    self.saveOfflinePIN(pin: pinInt)
                    self.viewModel?.updateOwnPIN(pin: secondPin, completion: { error in
                        DispatchQueue.main.async {
                            self.hideLoader()
                            if let error = error {
                                self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                            } else {
                                let localSecurityManager = LocalSecurityManager()
                                if localSecurityManager.savePIN(secondPin) {
                                    self.navigationController?.pushViewController(ViewControllerFactory.genericSuccessWhiteModal(type: .pinCreated, delegate: self), animated: true)
                                } else {
                                    self.showSimpleErrorAlert(title: "Error", message: "Failed to save PIN", buttonTitle: "Ok")
                                }
                                let uid = self.viewModel?.firebaseManager.auth.currentUser?.uid
                                if localSecurityManager.saveUID(uid ?? "") { }
                            }
                        }
                    })
                } else {
                    self.hideLoader()
                    self.showSimpleErrorAlert(title: "Error", message: "Invalid PIN format", buttonTitle: "Ok")
                }
            } else {
                self.hideLoader()
                self.showSimpleErrorAlert(title: "Error", message: "PINs do not match", buttonTitle: "Ok")
            }
        case .otherPersonPin:
            break
        }
    }
    
    private func saveOfflinePIN(pin: Int64) {
        let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
        let newOfflineData = OfflineData(context: context)
        newOfflineData.offlinePIN = pin
        do {
            try context.save()
            print("PIN guardado correctamente en Core Data.")
        } catch {
            print("Error al guardar el PIN: \(error)")
        }
    }

}

extension ProfileCreationPINViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let maxLength = 4
        let currentString: NSString = textField.text as NSString? ?? ""
        let newString: NSString = currentString.replacingCharacters(in: range, with: string) as NSString
        return newString.length <= maxLength && CharacterSet.decimalDigits.isSuperset(of: CharacterSet(charactersIn: string))
    }
}

extension ProfileCreationPINViewController: GenericSuccessWhiteModalDelegate {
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
        // Do nothing
    }
}
