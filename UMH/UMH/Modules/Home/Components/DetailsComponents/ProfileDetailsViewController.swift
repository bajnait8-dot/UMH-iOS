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
    private var isEditingMode = false
    
    // Variables para almacenar los valores originales
    private var originalName: String?
    private var originalEmail: String?
    private var originalCellPhone: String?
    private var originalSocialSecurityNumber: String?
    private var originalState: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initialConfiguration()
        NotificationCenter.default.addObserver(self, selector: #selector(userDefaultsDidChange(_:)), name: UserDefaults.didChangeNotification, object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupNavigationBar()
        setFieldsFromUserDefaults()
        fetchStates()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self)
    }
    
    @IBAction func editAction(_ sender: Any) {
        toogleEditButton()
    }
    
    @objc private func backButtonPressed() {
        if isEditingMode && hasUnsavedChanges() {
            showUnsavedChangesAlert()
        } else {
            navigationController?.popViewController(animated: true)
        }
    }
    
    private func hasUnsavedChanges() -> Bool {
        return nameTextField.text != originalName ||
               emailTextField.text != originalEmail ||
               cellPhoneTextField.text != originalCellPhone ||
               socialSecurityNumberTextField.text != originalSocialSecurityNumber ||
               statePicker.text != originalState
    }
    
    private func showUnsavedChangesAlert() {
        let alert = UIAlertController(title: "Unsaved Changes", message: "You have unsaved changes. Do you really want to leave without saving?", preferredStyle: .alert)
        let leaveAction = UIAlertAction(title: "Leave", style: .destructive) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        }
        let stayAction = UIAlertAction(title: "Stay", style: .cancel, handler: nil)
        alert.addAction(leaveAction)
        alert.addAction(stayAction)
        present(alert, animated: true, completion: nil)
    }
    
    private func initialConfiguration() {
        setupUI()
        registerForKeyboardNotifications()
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
            self.profileImage.image = UIImage(named: "AddProfileImage")
            return
        }
        
        DispatchQueue.main.async {
            self.profileImage.makeCircular()
            self.nameTextField.text = name
            self.emailTextField.text = email
            self.cellPhoneTextField.text = phone
            self.socialSecurityNumberTextField.text = nss
            self.statePicker.text = state
            self.profileImage.image = profileImage
            self.profileImage.makeCircular()
        }
    }
    
    private func toogleEditButton() {
        if !isEditingMode {
            // Almacena los valores originales
            originalName = nameTextField.text
            originalEmail = emailTextField.text
            originalCellPhone = cellPhoneTextField.text
            originalSocialSecurityNumber = socialSecurityNumberTextField.text
            originalState = statePicker.text
            
            // Habilita la edición de los campos de texto
            toggleTextFieldEditing(nameTextField)
            toggleTextFieldEditing(emailTextField)
            toggleTextFieldEditing(cellPhoneTextField)
            toggleTextFieldEditing(socialSecurityNumberTextField)
            toggleTextFieldEditing(statePicker)
            
            // Cambia el título del botón y la imagen
            editButton.setTitle("Save", for: .normal)
            editButton.setImage(UIImage(named: "SaveProfile"), for: .normal)
            isEditingMode = true
        } else {
            if hasUnsavedChanges() {
                saveData()
            }
            // Desactiva la edición de los campos de texto
            toggleTextFieldEditing(nameTextField)
            toggleTextFieldEditing(emailTextField)
            toggleTextFieldEditing(cellPhoneTextField)
            toggleTextFieldEditing(socialSecurityNumberTextField)
            toggleTextFieldEditing(statePicker)
            
            // Cambia el título del botón y la imagen de nuevo a "Edit"
            editButton.setTitle("Edit", for: .normal)
            editButton.setImage(UIImage(named: "EditProfile"), for: .normal)
            isEditingMode = false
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
        let backButton = UIBarButtonItem(image: backImage, style: .plain, target: self, action: #selector(backButtonPressed))
        navigationItem.leftBarButtonItem = backButton
    }
    
    private func fetchUserData() {
        viewModel?.getAndUpdateUserData(completion: { error in
            if let error = error {
                // Manage error
                print("Error occurred in details: \(error.localizedDescription)")
            } else {
                UserDefaults.standard.synchronize()
            }
        })
    }
    
    private func saveData() {
        updateData()
        viewModel?.updateUserData(completion: { error in
            if let error = error {
                print(error.localizedDescription)
            } else {
               // Manage success
            }
        })
    }
    
    private func saveImage(selectedImage: UIImage) {
        viewModel?.firebaseManager.uploadImageToFirestore(image: selectedImage, storageBucket: Constants.FirestoreKeys.FirestoreStorageKeys.profilePictures, completion: { success, photoURLString, error in
            if let error = error {
                self.showSimpleErrorAlert(message: "\(error.localizedDescription)")
            } else if success, let photoURLString = photoURLString {
                self.viewModel?.credentialManager.profilePhotoURL = photoURLString
                self.viewModel?.updateUserData(completion: { error in
                    self.saveData()
                    if let error = error {
                        print("Error uploading profile picture: \(error.localizedDescription)")
                    } else {
                        // Manage success
                    }
                })
            } else {
                self.showSimpleErrorAlert(message: "Failed to upload image.")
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
            saveImage(selectedImage: selectedImage)
        }
        dismiss(animated: true, completion: nil)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true, completion: nil)
    }
}
