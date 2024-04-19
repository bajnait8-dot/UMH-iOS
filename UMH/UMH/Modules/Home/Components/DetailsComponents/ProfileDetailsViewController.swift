//
//  ProfileDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 19/01/24.
//

import UIKit

class ProfileDetailsViewController: UIViewController {
    
    @IBOutlet var mainView: UIView!
    @IBOutlet weak var miProfileLabel: UILabel!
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
    
    @IBOutlet weak var insurancePolicyStack: UIStackView!
    @IBOutlet weak var insurancePolicyLabel: UILabel!
    @IBOutlet weak var insurancePolicyTextfield: UITextField!

    @IBOutlet weak var willStack: UIStackView!
    @IBOutlet weak var wilLabel: UILabel!
    @IBOutlet weak var willTextField: UITextField!
    
    var viewModel: ProfileMainViewModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        viewModel?.getAndUpdateUserData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupNavigationBar()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        updateFirestoreData()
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
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        miProfileLabel.text = NSLocalizedString("myProfileTitle", comment: "")
        myDataLabel.text = NSLocalizedString("profileDetailMyData", comment: "")
        editButton.setTitle(NSLocalizedString("profileDetailEdit", comment: ""), for: .normal)
        nameLabel.text = NSLocalizedString("profileDetailName", comment: "")
        emailLabel.text = NSLocalizedString("profileDetailEmail", comment: "")
        cellPhoneLabel.text = NSLocalizedString("profileDetailPhone", comment: "")
        insurancePolicyLabel.text = NSLocalizedString("profileDetailInsurance", comment: "")
        wilLabel.text = NSLocalizedString("profileDetailWill", comment: "")
        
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
        
        // Configuration
        emailTextField.text = viewModel?.credentialManager.userEmail
        cellPhoneTextField.text = viewModel?.credentialManager.userPhone
        nameTextField.text = viewModel?.credentialManager.userName
        insurancePolicyTextfield.text = viewModel?.credentialManager.insurancePolicy
        willTextField.text = viewModel?.credentialManager.userHasWill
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
    
    private func updateFirestoreData() {
        viewModel?.firebaseManager.updateMobileUser(uid: viewModel?.firebaseManager.auth.currentUser?.uid ?? "", newData: [
            Constants.FirestoreKeys.password: viewModel?.credentialManager.userPassword ?? "",
            Constants.FirestoreKeys.offlinePin: viewModel?.credentialManager.offlinePinAccess ?? "",
            Constants.FirestoreKeys.mail: viewModel?.credentialManager.userEmail ?? "",
            Constants.FirestoreKeys.fcmToken: CredentialManager.shared.pushTokenAPN ?? "",
            Constants.FirestoreKeys.platform: Constants.FirestoreKeys.mobilePlatform,
            Constants.FirestoreKeys.generatedByApi: false,
            Constants.FirestoreKeys.name: nameTextField.text ?? "",
            Constants.FirestoreKeys.phoneNumber: CredentialManager.shared.userPhone ?? "",
            Constants.FirestoreKeys.insurancePolicy: insurancePolicyTextfield.text ?? "",
            Constants.FirestoreKeys.will: willTextField.text ?? ""
        ], completion: { result, error in
            self.viewModel?.credentialManager.insurancePolicy = self.insurancePolicyTextfield.text
            self.viewModel?.credentialManager.userHasWill = self.willTextField.text
            self.viewModel?.credentialManager.userName = self.nameTextField.text
            if result {
                print("Exito al actualizar los datos")
            }
        })
    }
}
