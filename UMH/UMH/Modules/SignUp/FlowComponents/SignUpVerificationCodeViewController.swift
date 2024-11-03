//
//  SignUpVeriificationCodeViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import UIKit
import FirebaseAuth

class SignUpVerificationCodeViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var superiorLabel: UILabel!
    @IBOutlet weak var textField: UMHCustomTextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var verificationCode: UILabel!
    
    var model: SignUpViewModel!
    var phoneNumber: String = ""
    
    var verificationID: String?
    var countdownTimer: Timer?
    var remainingTime: Int = 0 {
        didSet {
            verificationCode.text = "\(NSLocalizedString("signUpVerificationCodeResendCode", comment: "").localized)\(remainingTime)"
            verificationCode.font = UIFont(name: "Inter", size: 14)
            verificationCode.textColor = UIColor(fromHex: "#1B1B3A")
            if remainingTime == 0 {
                countdownTimer?.invalidate()
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        model.firebaseManager.verifyPhoneNumber(phone: phoneNumber) { [weak self] success, error, verificationID in
            if let error = error {
                print(error.localizedDescription)
            } else if let verificationID = verificationID {
                self?.verificationID = verificationID
            }
        }
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        guard let code = textField.text else { return }
        if !code.isEmpty {
            self.navigationController?.pushViewController(ViewControllerFactory.signUpSecurityNumber, animated: true)
        } else {
            showSimpleErrorAlert(title: "Error", message: NSLocalizedString("alertPhoneCannotVerify", comment: ""), buttonTitle: "Ok")
        }
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension SignUpVerificationCodeViewController {
    private func setupUI() {
        textField.delegate = self
        continueButton.addTarget(self, action: #selector(continueButtonAction(_:)), for: .touchUpInside)
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        textField.layer.cornerRadius = 25
        textField.layer.masksToBounds = true
        textField.keyboardType = .numberPad
        continueButton.layer.cornerRadius = 20
        setCountDown(time: 30)
        superiorLabel.text = NSLocalizedString("signUpVerificationCode", comment: "").localized
        textField.placeholder = NSLocalizedString("signUpVerificationCodePlaceHolder", comment: "").localized
        continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
        continueButton.setTitleColor(.white, for: .disabled)
        backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
        
        // Initial state
        continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
        continueButton.setTitleColor(UIColor.gray, for: .disabled)
        continueButton.setTitleColor(UIColor.white, for: .normal)
        continueButton.isEnabled = false
    }
    
    private func setCountDown(time: Int) {
        verificationCode.isHidden = false
        remainingTime = time
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] timer in
            guard let self = self else { return }
            if self.remainingTime > 0 {
                self.remainingTime -= 1
            } else {
                timer.invalidate()
            }
        }
    }
    
    private func codeVerification(verificationID: String, code: String) {
        model.firebaseManager.verifyPhoneVerificationCode(verificationID: verificationID, verificationCode: code) { [weak self] success, error in
            if let error = error {
                self?.showSimpleErrorAlert(title: "Error", message: NSLocalizedString("alertPhoneCannotVerify", comment: ""), buttonTitle: "Ok")
                print("Error verifying phone code: \(error.localizedDescription)")
            } else {
                self?.navigationController?.pushViewController(ViewControllerFactory.signUpSecurityNumber, animated: true)
            }
        }
    }
    
    private func validateCodeAndEnableButton() {
        if let code = textField.text, code.count >= 4 && code.count <= 6 {
            continueButton.isEnabled = true
            continueButton.backgroundColor = UIColor(named: "UMHMidnightBlue")
        } else {
            continueButton.isEnabled = false
            continueButton.backgroundColor = UIColor(named: "UMHSkyBlue")
        }
    }
}

extension SignUpVerificationCodeViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        let newText = (currentText as NSString).replacingCharacters(in: range, with: string)
        guard newText.count <= 6 else {
            return false
        }
        
        let allowedCharacters = CharacterSet.decimalDigits
        let characterSet = CharacterSet(charactersIn: string)
        guard characterSet.isSubset(of: allowedCharacters) else {
            return false
        }
        validateCodeAndEnableButton()
        return true
    }
}
