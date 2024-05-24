//
//  ProfileCreationPhotoViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 25/04/24.
//

import UIKit
import PhotosUI

class ProfileCreationPhotoViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var selectFromGallery: UIButton!
    @IBOutlet weak var selfie: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var back: UIButton!
    
    var model: SignUpViewModel?
    var selectedImage: UIImage?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func selectFromgalleryAction(_ sender: Any) {
        showPhotoPicker()
    }
    
    @IBAction func takeSelfieAction(_ sender: Any) {
        openCamera()
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        uploadImage()
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension ProfileCreationPhotoViewController {
    private func setupUI() {
        continueButton.layer.cornerRadius = 20
        descriptionLabel.font = UIFont.interFont(weight: .regular, ofSize: 16.0)
        selectFromGallery.titleLabel?.font = UIFont.interFont(weight: .medium, ofSize: 14.0)
        selectFromGallery.titleLabel?.tintColor = UIColor(fromHex: "#1B1B3A")
        selfie.titleLabel?.font = UIFont.interFont(weight: .medium, ofSize: 14.0)
        selfie.titleLabel?.tintColor = UIColor(fromHex: "#1B1B3A")
        descriptionLabel.text = NSLocalizedString("signUpProfileCreationPhotoTitle", comment: "")
        selectFromGallery.setTitle(NSLocalizedString("signUpProfileCreationPhotoSelectPhoto", comment: ""), for: .normal)
        selfie.setTitle(NSLocalizedString("signUpProfileCreationPhotoTakeSelfie", comment: ""), for: .normal)
        continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
        back.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
        imageView.image = UIImage(named: "SignUpProfilePhoto")
    }
    
    private func uploadImage() {
        if let selectedImage = selectedImage {
            model?.firebaseManager.uploadImageToFirestore(image: selectedImage, storageBucket: Constants.FirestoreKeys.FirestoreStorageKeys.profilePictures, completion: { success, photoURLString, error in
                if let error = error {
                    self.showSimpleErrorAlert(message: "\(error.localizedDescription)")
                } else if success, let photoURLString = photoURLString {
                    self.model?.credentialsManager.profilePhotoURL = photoURLString
                    self.continueSignUpProcess()
                } else {
                    self.showSimpleErrorAlert(message: "Failed to upload image.")
                }
            })
        } else {
            self.continueSignUpProcess()
        }
    }

    private func continueSignUpProcess() {
        self.model?.insertDataIntoFirestoreUsingAPI(completion: { success, error in
            if success {
                print("El UID registrado con el API es: \(String(describing: self.model?.signUpModelResponde?.uid))")
                self.model?.credentialsManager.uidGeneratedByAPI = self.model?.signUpModelResponde?.uid
                self.model?.firebaseManager.startListeningAuthState()
                self.model?.insertEmailForAnalytics(email: self.model?.credentialsManager.userEmail ?? "", uid: self.model?.signUpModelResponde?.uid ?? "", completion: { success, error in
                    if success {
                        DispatchQueue.main.async {
                            self.navigationController?.pushViewController(ViewControllerFactory.homeTabBar(), animated: true)
                        }
                    } else if error != nil {
                        self.showSimpleErrorAlert(message: NSLocalizedString("alertErrorOnSingUpUser", comment: ""))
                    }
                })
            } else {
                if let error = error {
                    self.showSimpleErrorAlert(message: error.localizedDescription)
                } else {
                    self.showSimpleErrorAlert(message: NSLocalizedString("alertErrorOnSingUpUser", comment: ""))
                }
            }
        })
    }
}

// MARK: - Photo Picker Extension
extension ProfileCreationPhotoViewController: PHPickerViewControllerDelegate {
    func showPhotoPicker() {
        var configuration = PHPickerConfiguration()
        configuration.filter = .images
        
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true, completion: nil)
    }
    
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true, completion: nil)
        
        guard let itemProvider = results.first?.itemProvider else { return }
        
        if itemProvider.canLoadObject(ofClass: UIImage.self) {
            itemProvider.loadObject(ofClass: UIImage.self) { [weak self] image, error in
                if let error = error {
                    print("Error loading image: \(error.localizedDescription)")
                } else if let image = image as? UIImage {
                    DispatchQueue.main.async {
                        self?.selectedImage = image
                        self?.imageView.image = image
                    }
                }
            }
        }
    }
}

// MARK: - Camera Extension
extension ProfileCreationPhotoViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func openCamera() {
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            let imagePicker = UIImagePickerController()
            imagePicker.delegate = self
            imagePicker.sourceType = .camera
            imagePicker.cameraDevice = .front
            
            present(imagePicker, animated: true, completion: nil)
        } else {
            // Camera isn't available
        }
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let pickedImage = info[.originalImage] as? UIImage {
            selectedImage = pickedImage
            imageView.image = pickedImage
        }
        
        dismiss(animated: true, completion: nil)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true, completion: nil)
    }
}
