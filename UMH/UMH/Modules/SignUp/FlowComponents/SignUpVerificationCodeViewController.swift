//
//  SignUpVeriificationCodeViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 03/01/24.
//

import UIKit

class SignUpVerificationCodeViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var superiorLabel: UILabel!
    @IBOutlet weak var heightConstraint: NSLayoutConstraint!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var verificationCode: UILabel!
    
    var model: SignUpViewModel!
    var phoneNumer: String = ""
    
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
        model.firebaseManager.verifyPhoneNumber(phone: phoneNumer, completion: { result, error in
            if let error = error {
                print("Ha habido un error \(error)")
            }
        })
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        self.navigationController?.pushViewController(ViewControllerFactory.signUpOfflinePinVerification, animated: true)
    }
    
    @IBAction func backButtonAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension SignUpVerificationCodeViewController {
    private func setupUI() {
        textField.delegate = self
//        continueButton.isEnabled = false
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        textField.layer.cornerRadius = 25
        textField.layer.masksToBounds = true
        textField.keyboardType = .numberPad
        heightConstraint.constant = 50
        continueButton.layer.cornerRadius = 20
        setCountDown(time: 30)
        superiorLabel.text = NSLocalizedString("signUpVerificationCode", comment: "").localized
        textField.placeholder = NSLocalizedString("signUpVerificationCodePlaceHolder", comment: "").localized
        continueButton.setTitle(NSLocalizedString("continueButton", comment: "").localized, for: .normal)
        continueButton.setTitleColor(.white, for: .disabled)
        backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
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
}

extension SignUpVerificationCodeViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let updatedText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) ?? ""
        return true
    }
}
