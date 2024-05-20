//
//  SignUpOfflinePinValidationViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import UIKit

class SignUpSocialSecurityNumberViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var superiorLabel: UILabel!
    @IBOutlet weak var socialSecurityNumberTextField: UITextField!
    @IBOutlet weak var statesLabel: UILabel!
    @IBOutlet weak var statePicker: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    var model: SignUpViewModel!
    private let coreDataManager = CoreDataManager.shared
    private let pinManager = LocalSecurityManager()
    
    private var states: [String] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        updateContinueButtonState()
        fetchStates()
    }
    
    // MARK: - TODO: Re-define continue button action to salve the state and the SSN
    @IBAction func continueButtonAction(_ sender: Any) {
        guard let pinString = socialSecurityNumberTextField.text, !pinString.isEmpty,
              let verificationPinString = statePicker.text, !verificationPinString.isEmpty else {
            showAlert(message: NSLocalizedString("pinValidationCreationFailed", comment: ""))
            return
        }
        
        let savedPin = pinManager.savePIN(pinString)
        if savedPin {
            let attributes = ["offlinePin": pinString]
            self.model.saveDataToModelAndUserDefaults(value: pinString, forKey: .offlinePINAccess, completion: { _ in
                
            })
            coreDataManager.createObject(entityName: Constants.CoreDataKeys.offlineEntityName, attributes: attributes)
            self.navigationController?.pushViewController(ViewControllerFactory.signUpPasswordVerification(), animated: true)
        } else {
            showAlert(message: NSLocalizedString("pinCreationFailed", comment: ""))
        }
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension SignUpSocialSecurityNumberViewController {
    private func setupUI() {
        imageView.image = UIImage(named: "SignUpSecuritySocialNumber")
        continueButton.addTarget(self, action: #selector(continueButtonAction(_:)), for: .touchUpInside)
        socialSecurityNumberTextField.delegate = self
        statePicker.delegate = self
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKey))
        view.addGestureRecognizer(tapGesture)
        socialSecurityNumberTextField.layer.cornerRadius = 25
        socialSecurityNumberTextField.layer.masksToBounds = true
        socialSecurityNumberTextField.keyboardType = .numberPad
        statePicker.keyboardType = .numberPad
        continueButton.layer.cornerRadius = 20
        socialSecurityNumberTextField.isSecureTextEntry = false
        statePicker.isSecureTextEntry = false
        superiorLabel.text = NSLocalizedString("signUpCreatePin", comment: "").localized
        statesLabel.text = NSLocalizedString("signUpCreatePinConfirm", comment: "").localized
        continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
        backButton.setTitle(NSLocalizedString("backButton", comment: "").localized, for: .normal)
        continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
        continueButton.setTitleColor(UIColor.gray, for: .disabled)
        continueButton.setTitleColor(UIColor.white, for: .normal)
        continueButton.isEnabled = false
        
        let statesPickerView = UIPickerView()
        statesPickerView.delegate = self
        statesPickerView.dataSource = self
        statePicker.inputView = statesPickerView
        statePicker.placeholder = NSLocalizedString("signUpSelectState", comment: "")
    }
    
    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        let okAction = UIAlertAction(title: "OK", style: .default, handler: nil)
        alert.addAction(okAction)
        present(alert, animated: true, completion: nil)
    }
    
    private func updateContinueButtonState() {
        guard let pin = socialSecurityNumberTextField.text, let verificationPin = statePicker.text else {
            continueButton.isEnabled = false
            continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
            return
        }
        
        let pinRegex = #"^\d{4}$"#
        let pinTest = NSPredicate(format:"SELF MATCHES %@", pinRegex)
        
        if pinTest.evaluate(with: pin) && pinTest.evaluate(with: verificationPin) && pin == verificationPin {
            continueButton.isEnabled = true
            continueButton.backgroundColor = UIColor(named: "UMHMidnightBlue")
        } else {
            continueButton.isEnabled = false
            continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
        }
    }
    
    private func fetchStates() {
        model.fetchStates { [weak self] (states, error) in
            if let error = error {
                self?.showAlert(message: error.localizedDescription)
                return
            }
            
            guard let states = states else {
                print("No states found")
                return
            }
            
            self?.states = states
            DispatchQueue.main.async {
                if let statesPickerView = self?.statePicker.inputView as? UIPickerView {
                    print("States loaded: \(states.count)")
                    statesPickerView.reloadAllComponents()
                }
            }
        }
    }
}

extension SignUpSocialSecurityNumberViewController: UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        let keyboardToolbar = UIToolbar()
        keyboardToolbar.sizeToFit()
        let flexBarButton = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneBarButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(dismissKey))
        keyboardToolbar.items = [flexBarButton, doneBarButton]
        textField.inputAccessoryView = keyboardToolbar
    }
}

extension SignUpSocialSecurityNumberViewController {
    @objc func dismissKey() {
        view.endEditing(true)
        updateContinueButtonState()
    }
}

extension SignUpSocialSecurityNumberViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return states.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return states[row]
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        guard row < states.count else {
            print("Index out of range")
            return
        }
        statePicker.text = states[row]
    }
}
