//
//  ProfileDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 19/01/24.
//

import UIKit

class ProfileDetailsViewController: UIViewController {
    
    @IBOutlet var mainView: UIView!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var scrollViewContainer: UIView!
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
    @IBOutlet weak var socialSecurityNumberStack: UIStackView!
    @IBOutlet weak var socialSecurityNumberLabel: UILabel!
    @IBOutlet weak var socialSecurityNumberTextField: UITextField!
    @IBOutlet weak var stateStack: UIStackView!
    @IBOutlet weak var stateLabel: UILabel!
    @IBOutlet weak var statePicker: UITextField!
    @IBOutlet weak var profileImage: UIImageView!
    
    var viewModel: ProfileMainViewModel?
    private var states: [String] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        initialConfiguration()
        NotificationCenter.default.addObserver(self, selector: #selector(userDefaultsDidChange(_:)), name: UserDefaults.didChangeNotification, object: nil)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(backButtonTapped))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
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
        toggleTextFieldEditing(socialSecurityNumberTextField)
        toggleTextFieldEditing(statePicker)
    }
}

extension ProfileDetailsViewController {
    private func initialConfiguration() {
        setupUI()
        registerForKeyboardNotifications()
        setFieldsFromUserDefaults()
        fetchStates()
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(didTapProfileImage(_:)))
        profileImage.isUserInteractionEnabled = true
        profileImage.addGestureRecognizer(tapGesture)
    }
    
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        scrollView.backgroundColor = .white
        scrollViewContainer.backgroundColor = .white
        mainView.backgroundColor = .white
        view.backgroundColor = .white
        myProfileLabel.text = NSLocalizedString("myProfileTitle", comment: "")
        myDataLabel.text = NSLocalizedString("profileDetailMyData", comment: "")
        editButton.setTitle(NSLocalizedString("profileDetailEdit", comment: ""), for: .normal)
        nameLabel.text = NSLocalizedString("profileDetailName", comment: "")
        emailLabel.text = NSLocalizedString("profileDetailEmail", comment: "")
        cellPhoneLabel.text = NSLocalizedString("profileDetailPhone", comment: "")
        socialSecurityNumberLabel.text = NSLocalizedString("profileDetailSocialSecurityNumber", comment: "")
        stateLabel.text = NSLocalizedString("profileDetailState", comment: "")
        statePicker.delegate = self
        statePicker.keyboardType = .numberPad
        statePicker.isSecureTextEntry = false
        let statesPickerView = UIPickerView()
        statesPickerView.delegate = self
        statesPickerView.dataSource = self
        statePicker.inputView = statesPickerView
        mainView.backgroundColor = UIColor(fromHex: "#F6F7F8")
        configureStackView(nameStack, borderColor: "#EEEEF2")
        configureTextField(nameTextField, placeholder: NSLocalizedString("nameAndLastNameProfile", comment: ""))

        configureStackView(emailStack, borderColor: "#EEEEF2")
        configureTextField(emailTextField, placeholder: NSLocalizedString("emailProfile", comment: ""))

        configureStackView(cellPhoneStack, borderColor: "#EEEEF2")
        configureTextField(cellPhoneTextField, placeholder: NSLocalizedString("phoneProfile", comment: ""))

        configureStackView(socialSecurityNumberStack, borderColor: "#EEEEF2")
        configureTextField(socialSecurityNumberTextField, placeholder: "00000000")

        configureStackView(stateStack, borderColor: "#EEEEF2")
        configureTextField(statePicker, placeholder: NSLocalizedString("yesnoProfileOptions", comment: ""))
    }
    
    private func setFieldsFromUserDefaults() {
        guard let name = viewModel?.credentialManager.userName,
              let email = viewModel?.credentialManager.userEmail,
              let phone = viewModel?.credentialManager.userPhone,
              let nss = viewModel?.credentialManager.socialSecurityNumber,
              let state = viewModel?.credentialManager.state else { return }
        guard let profileImage = viewModel?.credentialManager.userProfileImage else {
            profileImage.image = UIImage(named: "AddProfileImage")
            profileImage.makeCircular()
            return
        }
        
        DispatchQueue.main.async {
            self.nameTextField.text = name
            self.emailTextField.text = email
            self.cellPhoneTextField.text = phone
            self.socialSecurityNumberTextField.text = nss
            self.statePicker.text = state
            self.profileImage.image = profileImage
            self.profileImage.makeCircular()
        }
    }
    
    private func updateData() {
        guard let name = nameTextField.text else { return }
        viewModel?.credentialManager.userName = name
        guard let email = emailTextField.text else { return }
        viewModel?.credentialManager.userEmail = email
        guard let phone = cellPhoneTextField.text else { return }
        viewModel?.credentialManager.userPhone = phone
        guard let insurancePolicy = socialSecurityNumberTextField.text else { return }
        viewModel?.credentialManager.insurancePolicy = insurancePolicy
        guard let userHasWill = statePicker.text else { return }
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
    
    @objc private func backButtonTapped() {
        updateData()
        viewModel?.updateUserData(completion: { error in
            if let error = error {
                print(error.localizedDescription)
            } else {
               // Manage success
            }
        })
    }
    
    private func registerForKeyboardNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(_:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    private func fetchStates() {
        viewModel?.fetchStates { [weak self] (states, error) in
            if let error = error {
                self?.showSimpleErrorAlert(message: error.localizedDescription)
                return
            }
            guard let states = states else { return }
            self?.states = states
            DispatchQueue.main.async {
                if let statesPickerView = self?.statePicker.inputView as? UIPickerView {
                    print("States loaded: \(states.count)")
                    statesPickerView.reloadAllComponents()
                }
            }
        }
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let keyboardHeight = keyboardFrame.height

        let textFieldsMaxY = [nameStack, emailStack, cellPhoneStack, socialSecurityNumberStack, stateStack].compactMap { $0?.frame.maxY ?? 0 + mainView.frame.origin.y }.max() ?? 0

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
    
    @objc private func didTapProfileImage(_ sender: UITapGestureRecognizer) {
        let imagePickerController = UIImagePickerController()
        imagePickerController.delegate = self
        imagePickerController.sourceType = .photoLibrary
        
        let alertController = UIAlertController(title: "Choose Image", message: nil, preferredStyle: .actionSheet)
        alertController.addAction(UIAlertAction(title: "Camera", style: .default, handler: { _ in
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                imagePickerController.sourceType = .camera
                self.present(imagePickerController, animated: true, completion: nil)
            } else {
                print("Camera not available")
            }
        }))
        alertController.addAction(UIAlertAction(title: "Photo Library", style: .default, handler: { _ in
            self.present(imagePickerController, animated: true, completion: nil)
        }))
        alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        
        present(alertController, animated: true, completion: nil)
    }
    
    @objc func userDefaultsDidChange(_ notification: Notification) {
        guard notification.object as? UserDefaults == UserDefaults.standard else {
            return
        }
        setFieldsFromUserDefaults()
    }
}

extension ProfileDetailsViewController: UIPickerViewDataSource, UIPickerViewDelegate {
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
        guard row < states.count else { return }
        statePicker.text = states[row]
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == socialSecurityNumberTextField {
            if let text = textField.text, let textRange = Range(range, in: text) {
                let updatedText = text.replacingCharacters(in: textRange, with: string)
                if updatedText.count > 4 {
                    return false
                }
                let nonDigitCharacters = CharacterSet.decimalDigits.inverted
                if updatedText.rangeOfCharacter(from: nonDigitCharacters) != nil {
                    return false
                }
            }
        }
        return true
    }
}

extension ProfileDetailsViewController: UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        let keyboardToolbar = UIToolbar()
        keyboardToolbar.sizeToFit()
        let flexBarButton = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneBarButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(dismissKey))
        keyboardToolbar.items = [flexBarButton, doneBarButton]
        textField.inputAccessoryView = keyboardToolbar
    }
}

extension ProfileDetailsViewController {
    @objc func dismissKey() {
        view.endEditing(true)
        updateData()
    }
}

extension ProfileDetailsViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let selectedImage = info[.originalImage] as? UIImage {
            profileImage.image = selectedImage
            profileImage.makeCircular()
            viewModel?.credentialManager.userProfileImage = selectedImage
            viewModel?.firebaseManager.uploadImageToFirestore(image: selectedImage, storageBucket: Constants.FirestoreKeys.FirestoreStorageKeys.profilePictures, completion: { success, photoURLString, error in
                if let error = error {
                    self.showSimpleErrorAlert(message: "\(error.localizedDescription)")
                } else if success, let photoURLString = photoURLString {
                    self.viewModel?.credentialManager.profilePhotoURL = photoURLString
                    self.viewModel?.updateUserData(completion: { error in
                        if let error = error {
                            self.showSimpleErrorAlert(message: "\(error.localizedDescription)")
                        } else {
                            // Manage success
                        }
                    })
                } else {
                    self.showSimpleErrorAlert(message: "Failed to upload image.")
                }
            })
        }
        dismiss(animated: true, completion: nil)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true, completion: nil)
    }
}
