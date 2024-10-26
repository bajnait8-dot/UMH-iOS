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
    @IBOutlet weak var nameTextField: UMHCustomTextField!
    @IBOutlet weak var emailStack: UIStackView!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var emailTextField: UMHCustomTextField!
    @IBOutlet weak var cellPhoneStack: UIStackView!
    @IBOutlet weak var cellPhoneLabel: UILabel!
    @IBOutlet weak var cellPhoneTextField: UMHCustomTextField!
    @IBOutlet weak var socialSecurityNumberStack: UIStackView!
    @IBOutlet weak var socialSecurityNumberLabel: UILabel!
    @IBOutlet weak var socialSecurityNumberTextField: UMHCustomTextField!
    @IBOutlet weak var stateStack: UIStackView!
    @IBOutlet weak var stateLabel: UILabel!
    @IBOutlet weak var statePicker: UMHCustomTextField!
    @IBOutlet weak var profileImage: UIImageView!
    
    var viewModel: ProfileMainViewModel?
    private var states: [String] = []
    private var isEditingMode = false
    private var loaderView: UIView!
    
    // Original states variables
    private var originalName: String?
    private var originalEmail: String?
    private var originalCellPhone: String?
    private var originalSocialSecurityNumber: String?
    private var originalState: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBasicLoader()
        initialConfiguration()
        NotificationCenter.default.addObserver(self, selector: #selector(userDefaultsDidChange(_:)), name: UserDefaults.didChangeNotification, object: nil)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchUserData()
        setupNavigationBar()
        fetchStates()
        updateFields()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self)
    }
    
    @IBAction func editAction(_ sender: Any) {
        toogleEditButton()
    }
}

extension ProfileDetailsViewController {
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
        
        emailTextField.configureKeyboard(type: .emailAddress)
        cellPhoneTextField.configureKeyboard(type: .numberPad)
        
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
        // EEEEF2
        configureStackView(nameStack, borderColor: "#FFFFF")
        configureTextField(nameTextField, placeholder: NSLocalizedString("nameAndLastNameProfile", comment: ""))
        
        configureStackView(emailStack, borderColor: "#FFFFF")
        configureTextField(emailTextField, placeholder: NSLocalizedString("emailProfile", comment: ""))
        
        configureStackView(cellPhoneStack, borderColor: "#FFFFF")
        configureTextField(cellPhoneTextField, placeholder: NSLocalizedString("phoneProfile", comment: ""))
        
        configureStackView(socialSecurityNumberStack, borderColor: "#FFFFF")
        configureTextField(socialSecurityNumberTextField, placeholder: "00000000")
        
        socialSecurityNumberTextField.delegate = self
        
        configureStackView(stateStack, borderColor: "#FFFFF")
        configureTextField(statePicker, placeholder: NSLocalizedString("yesnoProfileOptions", comment: ""))
    }
    
    private func updateFields() {
        guard let viewModel = viewModel else { return }
        guard let name = viewModel.credentialManager.userName,
              let email = viewModel.credentialManager.userEmail,
              let phone = viewModel.credentialManager.userPhone,
              let nss = viewModel.credentialManager.socialSecurityNumber,
              let state = viewModel.credentialManager.state else { return }
        
        if let profileDownloadedImage = viewModel.credentialManager.userProfileImage {
            DispatchQueue.main.async {
                self.profileImage.image = profileDownloadedImage
                self.profileImage.makeCircular()
            }
        } else {
            DispatchQueue.main.async {
                self.profileImage.image = UIImage(named: "AddProfileImage")
            }
        }
        
        DispatchQueue.main.async {
            self.nameTextField.text = name
            self.emailTextField.text = email
            self.cellPhoneTextField.text = phone
            self.socialSecurityNumberTextField.text = nss
            self.statePicker.text = state
            self.view.setNeedsDisplay()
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
        guard let socialSecurityNumber = socialSecurityNumberTextField.text else { return }
        viewModel?.credentialManager.socialSecurityNumber = socialSecurityNumber
        guard let state = statePicker.text else { return }
        viewModel?.credentialManager.state = state
        viewModel?.updateDataOnUserDefaultsAndFirestore()
    }
    
    private func removeData() {
        viewModel?.credentialManager.userName = nil
        viewModel?.credentialManager.userEmail = nil
        viewModel?.credentialManager.userPhone = nil
        viewModel?.credentialManager.socialSecurityNumber = nil
        viewModel?.credentialManager.state = nil
        viewModel?.credentialManager.userProfileImage = nil
        viewModel?.updateDataOnUserDefaultsAndFirestore()
        nameTextField.text = ""
        profileImage.image = UIImage(named: "AddProfileImage")
        emailTextField.text = ""
        cellPhoneTextField.text = ""
        socialSecurityNumberTextField.text = ""
        statePicker.text = ""
    }
    
    private func configureStackView(_ stackView: UIStackView, borderColor: String) {
        stackView.layer.cornerRadius = 8.0
        stackView.layer.borderWidth = 1.0
        stackView.layer.borderColor = UIColor(fromHex: borderColor).cgColor
    }
    
    private func configureTextField(_ textField: UITextField, placeholder: String) {
        textField.borderStyle = .none
        textField.backgroundColor = UIColor.white
        textField.layer.borderWidth = 1.0
        textField.layer.borderColor = UIColor(fromHex: "#EEEEF2").cgColor
        textField.layer.cornerRadius = 8.0
        textField.tintColor = UIColor.black
        textField.placeholder = placeholder
        textField.isEnabled = true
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
        showBasicLoader()
        viewModel?.getAndUpdateUserData(completion: { error in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if let error = error {
                    self.hideBasicLoader()
                    self.removeData()
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok", okActionHandler: { _ in
                        self.dismiss(animated: true)
                    })
                } else {
                    UserDefaults.standard.synchronize()
                    self.hideBasicLoader()
                }
            }
        })
    }
    
    private func setupBasicLoader() {
        loaderView = UIView(frame: UIScreen.main.bounds)
        loaderView?.backgroundColor = UIColor.white.withAlphaComponent(1.0)
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.center = loaderView!.center
        activityIndicator.startAnimating()
        loaderView?.addSubview(activityIndicator)
        UIApplication.shared.keyWindowInConnectedScenes?.addSubview(loaderView!)
        loaderView?.isHidden = true
    }
    
    private func showBasicLoader() {
        loaderView?.isHidden = false
    }
    
    private func hideBasicLoader() {
        loaderView?.isHidden = true
    }
    
    private func saveData() {
        updateData()
        viewModel?.updatePersonalUserData(completion: { error in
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
                self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
            } else if success, let photoURLString = photoURLString {
                self.viewModel?.credentialManager.profilePhotoURL = photoURLString
                self.viewModel?.updatePersonalUserData(completion: { error in
                    DispatchQueue.main.async {
                        self.saveData()
                        if let error = error {
                            print("Error uploading profile picture: \(error.localizedDescription)")
                        } else {
                            // Manage success
                        }
                    }
                })
            } else {
                self.showSimpleErrorAlert(title: "Error", message: "Failed to upload photo", buttonTitle: "Ok")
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
                self?.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                return
            }
            guard let states = states else { return }
            self?.states = states
            DispatchQueue.main.async {
                if let statesPickerView = self?.statePicker.inputView as? UIPickerView {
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
        updateFields()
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
                return updatedText.rangeOfCharacter(from: nonDigitCharacters) == nil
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
