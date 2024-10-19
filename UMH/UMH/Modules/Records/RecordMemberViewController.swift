//
//  RecordMemberViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 25/01/24.
//

import UIKit

class RecordMemberViewController: UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var enterMailLabel: UILabel!
    @IBOutlet weak var mailtextField: UMHCustomTextField!
    @IBOutlet weak var cellPhoneLabel: UILabel!
    @IBOutlet weak var cellPhoneTextField: UMHCustomTextField!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var nameTextField: UMHCustomTextField!
    @IBOutlet weak var relationshipLabel: UILabel!
    @IBOutlet weak var relationshipTextField: UMHCustomTextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var notNowButton: UIButton!
    @IBOutlet weak var imageView: UIImageView!
    
    var viewModel: RecordMemberViewmodel?
    private let relationshipPickerView = UIPickerView()
    private var memberPhotoUrl: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupLoaderView()
        fetchRelationShips()
        relationshipPickerView.delegate = self
        relationshipPickerView.dataSource = self
        relationshipTextField.isEnabled = true
        relationshipTextField.placeholder = NSLocalizedString("selectRelationtTitle", comment: "")
        relationshipTextField.inputView = relationshipPickerView
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        addFamilyMember()
    }
    
    @IBAction func notNowAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        mailtextField.configureKeyboard(type: .emailAddress)
        cellPhoneTextField.configureKeyboard(type: .phonePad)
        setupTapGesture()
        let relationshipPickerView = UIPickerView()
        relationshipPickerView.delegate = self
        relationshipTextField.isEnabled = true
        relationshipTextField.placeholder = NSLocalizedString("selectRelationtTitle", comment: "")
        relationshipTextField.inputView = relationshipPickerView
        let firstPickerImageView = UIImageView(image: UIImage(named: "pickerImage"))
        firstPickerImageView.contentMode = .center
        firstPickerImageView.frame = CGRect(x: 0, y: 0, width: firstPickerImageView.frame.width + 43, height: firstPickerImageView.frame.height)
        relationshipTextField.rightView = firstPickerImageView
        relationshipTextField.rightViewMode = .always
        let relationshipPickerToolbar = UIToolbar()
        relationshipPickerToolbar.sizeToFit()
        let relationshipPickerFlexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let relationshipPickerTitleButton = UIBarButtonItem(title: NSLocalizedString("selectRelationtMessage", comment: ""), style: .plain, target: nil, action: nil)
        let relationshipPickerDoneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(doneButtonPressed))
        relationshipPickerToolbar.setItems([relationshipPickerFlexibleSpace, relationshipPickerTitleButton, relationshipPickerFlexibleSpace, relationshipPickerDoneButton], animated: true)
        relationshipTextField.inputAccessoryView = relationshipPickerToolbar
        continueButton.layer.cornerRadius = 20
        notNowButton.layer.cornerRadius = 20
        
        titleLabel.text = NSLocalizedString("recordMemberTitle", comment: "")
        enterMailLabel.text = NSLocalizedString("recordMemberEnterMail", comment: "")
        mailtextField.placeholder = NSLocalizedString("recordMemberEntermailPlaceHolder", comment: "")
        cellPhoneLabel.text = NSLocalizedString("recordMemberEnterPhone", comment: "")
        cellPhoneTextField.placeholder = NSLocalizedString("recordMemberEnterPhonePlaceholder", comment: "")
        nameLabel.text = NSLocalizedString("recordMemberName", comment: "")
        nameTextField.placeholder = NSLocalizedString("recordMemberNamePlaceholder", comment: "")
        relationshipLabel.text = NSLocalizedString("recordMemberRelationship", comment: "")
        relationshipTextField.placeholder = NSLocalizedString("recordMemberRelationshipPlaceholder", comment: "")
        continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
        notNowButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
        continueButton.backgroundColor = UIColor(hex: "#E1E8FB")
        continueButton.setTitleColor(UIColor(hex: "#273B80"), for: .normal)
        notNowButton.setTitleColor(UIColor(hex: "#273B80"), for: .normal)
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(didTapProfileImage(_:)))
        imageView.isUserInteractionEnabled = true
        imageView.addGestureRecognizer(tapGesture)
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
    
    private func fetchRelationShips() {
        viewModel?.fetchFamiliarRelationShips(completion: { error in
            DispatchQueue.main.async {
                if let error = error {
                    print(error)
                } else {
                    self.relationshipPickerView.reloadAllComponents()
                }
            }
        })
    }
    
    private func setupTapGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc private func handleTap() {
        relationshipTextField.resignFirstResponder()
    }
    
    @objc func doneButtonPressed() {
        relationshipTextField.resignFirstResponder()
    }
    
    private func addFamilyMember() {
        guard let email = mailtextField.text else { return }
        guard let name = nameTextField.text else { return }
        guard let phone = cellPhoneTextField.text else { return }
        guard let relationShip = relationshipTextField.text else { return }
        showLoader()
        viewModel?.addFamilyMember(email: email, name: name, phone: phone, relationship: relationShip, imageUrl: memberPhotoUrl, completion: { error in
            DispatchQueue.main.async {
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok") { action in
                        self.hideLoader()
                    }
                } else {
                    self.hideLoader()
                    self.showSimpleErrorAlert(title: "Success", message: NSLocalizedString("familiarAddedSucces", comment: ""), buttonTitle: "Ok") { action in
                        self.navigationController?.popViewController(animated: true)
                    }
                }
            }
        })
    }
    
    private func saveImage(selectedImage: UIImage) {
        viewModel?.firebaseManager.uploadImageToFirestore(image: selectedImage, storageBucket: Constants.FirestoreKeys.FirestoreStorageKeys.profilePictures, completion: { [self] success, photoURLString, error in
            if let error = error {
                self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
            } else if success, let photoURLString = photoURLString {
                memberPhotoUrl = photoURLString
            } else {
                self.showSimpleErrorAlert(title: "Error", message: "Failed to upload photo", buttonTitle: "Ok")
            }
        })
    }
}

extension RecordMemberViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView == relationshipPickerView {
            return viewModel?.familiarRelationships.count ?? 0
        }
        return 0
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView == relationshipPickerView {
            return viewModel?.familiarRelationships[row]
        }
        return nil
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == relationshipPickerView {
            relationshipTextField.text = viewModel?.familiarRelationships[row]
        }
    }
}

extension RecordMemberViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let selectedImage = info[.originalImage] as? UIImage {
            imageView.image = selectedImage
            imageView.makeCircular()
            saveImage(selectedImage: selectedImage)
        }
        dismiss(animated: true, completion: nil)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true, completion: nil)
    }
}
