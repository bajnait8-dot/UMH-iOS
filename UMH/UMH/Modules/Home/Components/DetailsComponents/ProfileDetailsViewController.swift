//
//  ProfileDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 19/01/24.
//

import UIKit

class ProfileDetailsViewController: UIViewController {

    @IBOutlet var mainView: UIView!
    @IBOutlet weak var myProfileLabel: UILabel!
    @IBOutlet weak var myDataLabel: UILabel!
    @IBOutlet weak var editButton: UIButton!
    @IBOutlet weak var nameStack: UIStackView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var emailStack: UIStackView!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var cellPhoneStack: UIStackView!
    @IBOutlet weak var cellPhoneLabel: UILabel!
    @IBOutlet weak var cellPhoneTextField: UITextField!
    
    // Now this contains NSS
    @IBOutlet weak var insurancePolicyStack: UIStackView!
    @IBOutlet weak var insurancePolicyLabel: UILabel!
    @IBOutlet weak var insurancePolicyTextfield: UITextField!
    
    // This contains the State
    @IBOutlet weak var willStack: UIStackView!
    @IBOutlet weak var wilLabel: UILabel!
    @IBOutlet weak var willTextField: UITextField!
    @IBOutlet weak var profileImage: UIImageView!
    

    var viewModel: ProfileMainViewModel?

    override func viewDidLoad() {
        super.viewDidLoad()
        initialConfiguration()
        NotificationCenter.default.addObserver(self, selector: #selector(userDefaultsDidChange(_:)), name: UserDefaults.didChangeNotification, object: nil)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupNavigationBar()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
    }

    @IBAction func editAction(_ sender: Any) {
        toggleTextFieldEditing(nameTextField)
        toggleTextFieldEditing(emailTextField)
        toggleTextFieldEditing(cellPhoneTextField)
        toggleTextFieldEditing(insurancePolicyTextfield)
        toggleTextFieldEditing(willTextField)
    }
}

extension ProfileDetailsViewController {
    private func initialConfiguration() {
        setupUI()
        registerForKeyboardNotifications()
        setFieldsFromUserDefaults()
    }
    
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        myProfileLabel.text = NSLocalizedString("myProfileTitle", comment: "")
        myDataLabel.text = NSLocalizedString("profileDetailMyData", comment: "")
        editButton.setTitle(NSLocalizedString("profileDetailEdit", comment: ""), for: .normal)
        nameLabel.text = NSLocalizedString("profileDetailName", comment: "")
        emailLabel.text = NSLocalizedString("profileDetailEmail", comment: "")
        cellPhoneLabel.text = NSLocalizedString("profileDetailPhone", comment: "")
        insurancePolicyLabel.text = NSLocalizedString("profileDetailSocialSecurityNumber", comment: "")
        wilLabel.text = NSLocalizedString("profileDetailState", comment: "")

        mainView.backgroundColor = UIColor(fromHex: "#F6F7F8")
        configureStackView(nameStack, borderColor: "#EEEEF2")
        configureTextField(nameTextField, placeholder: NSLocalizedString("nameAndLastNameProfile", comment: ""))

        configureStackView(emailStack, borderColor: "#EEEEF2")
        configureTextField(emailTextField, placeholder: NSLocalizedString("emailProfile", comment: ""))

        configureStackView(cellPhoneStack, borderColor: "#EEEEF2")
        configureTextField(cellPhoneTextField, placeholder: NSLocalizedString("phoneProfile", comment: ""))

        configureStackView(insurancePolicyStack, borderColor: "#EEEEF2")
        configureTextField(insurancePolicyTextfield, placeholder: "00000000")

        configureStackView(willStack, borderColor: "#EEEEF2")
        configureTextField(willTextField, placeholder: NSLocalizedString("yesnoProfileOptions", comment: ""))
    }
    
    private func setFieldsFromUserDefaults() {
        guard let name = viewModel?.credentialManager.userName,
              let email = viewModel?.credentialManager.userEmail,
              let phone = viewModel?.credentialManager.userPhone,
              let nss = viewModel?.credentialManager.socialSecurityNumber,
              let state = viewModel?.credentialManager.state,
              let profileImage = viewModel?.credentialManager.userProfileImage else { return }
        
        DispatchQueue.main.async {
            self.nameTextField.text = name
            self.emailTextField.text = email
            self.cellPhoneTextField.text = phone
            self.insurancePolicyTextfield.text = nss
            self.willTextField.text = state
            self.profileImage.image = profileImage
            self.profileImage.makeCircular()
        }
    }
    
    @objc func userDefaultsDidChange(_ notification: Notification) {
        guard notification.object as? UserDefaults == UserDefaults.standard else {
            return
        }
        setFieldsFromUserDefaults()
    }
    
    private func updateData() {
        guard let name = nameTextField.text else { return }
        viewModel?.credentialManager.userName = name
        guard let email = emailTextField.text else { return }
        viewModel?.credentialManager.userEmail = email
        guard let phone = cellPhoneTextField.text else { return }
        viewModel?.credentialManager.userPhone = phone
        guard let insurancePolicy = insurancePolicyTextfield.text else { return }
        viewModel?.credentialManager.insurancePolicy = insurancePolicy
        guard let userHasWill = willTextField.text else { return }
        viewModel?.credentialManager.userHasWill = userHasWill
        viewModel?.updateDataOnUserDefaultsAndFirestore()
    }

    private func configureStackView(_ stackView: UIStackView, borderColor: String) {
        stackView.layer.cornerRadius = 8.0
        stackView.layer.borderWidth = 1.0
        stackView.layer.borderColor = UIColor(fromHex: borderColor).cgColor
    }

    private func configureTextField(_ textField: UITextField, placeholder: String) {
        textField.borderStyle = .none
        textField.backgroundColor = UIColor.clear
        textField.layer.borderWidth = 0.0
        textField.layer.borderColor = UIColor.clear.cgColor
        textField.tintColor = UIColor.clear
        textField.placeholder = placeholder
        textField.isEnabled = false
    }

    private func toggleTextFieldEditing(_ textField: UITextField) {
        textField.isEnabled = !textField.isEnabled
    }

    private func setupNavigationBar() {
        let backImage = UIImage(systemName: "arrow.backward")?.withTintColor(.black)
        navigationController?.navigationBar.backIndicatorImage = backImage
        navigationController?.navigationBar.backIndicatorTransitionMaskImage = backImage
        navigationItem.backBarButtonItem = UIBarButtonItem(title: "", style: .plain, target: nil, action: nil)
        UIBarButtonItem.appearance().tintColor = UIColor(fromHex: "#4A4A4A")
    }
    
    private func registerForKeyboardNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let keyboardHeight = keyboardFrame.height

        let textFieldsMaxY = [nameStack, emailStack, cellPhoneStack, insurancePolicyStack, willStack].compactMap { $0?.frame.maxY ?? 0 + mainView.frame.origin.y }.max() ?? 0

        let amountToMove = textFieldsMaxY - (view.frame.height - keyboardHeight)

        if amountToMove > 0 {
            UIView.animate(withDuration: 0.3) {
                self.view.frame.origin.y = -amountToMove
            }
        }
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        UIView.animate(withDuration: 0.3) {
            self.view.frame.origin.y = 0
        }
    }
}
