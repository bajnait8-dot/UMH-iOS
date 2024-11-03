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
        imageView.image = UIImage(named: "signupProfileCreationPhoto")
        imageView.contentMode = .scaleAspectFill
        imageView.makeCircular()
    }
    
    private func uploadImage() {
        if let selectedImage = selectedImage {
            model?.firebaseManager.uploadImageToFirestore(image: selectedImage, storageBucket: Constants.FirestoreKeys.FirestoreStorageKeys.profilePictures, completion: { success, photoURLString, error in
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else if success, let photoURLString = photoURLString {
                    self.model?.credentialsManager.profilePhotoURL = photoURLString
                    self.continueSignUpProcess()
                } else {
                    self.showSimpleErrorAlert(title: "Error", message: "Failed to upload photo", buttonTitle: "Ok")
                }
            })
        } else {
            self.continueSignUpProcess()
        }
    }

    private func continueSignUpProcess() {
        CredentialManager.shared.userCompletesTheirProfile = true
        UserDefaults.standard.set(true, forKey: Constants.UserDefaultsKeys.userCompletesTheirProfile)
        UserDefaults.standard.synchronize()
        self.model?.registerUserOnFinalStep(completion: { success, error in
            if success {
                self.model?.firebaseManager.startListeningAuthState()
                self.model?.insertEmailForAnalytics(email: self.model?.credentialsManager.userEmail ?? "", uid: self.model?.credentialsManager.uidGeneratedByFirebase ?? "", completion: { success, error in
                    if success {
                        DispatchQueue.main.async {
                            self.model?.credentialsManager.userCompletesTheirProfile = true
                            UserDefaults.standard.set(true, forKey: Constants.UserDefaultsKeys.userCompletesTheirProfile)
                            UserDefaults.standard.synchronize()
                            self.navigationController?.pushViewController(ViewControllerFactory.genericSuccessWhiteModal(type: .profileCreated, delegate: self), animated: true)
                        }
                    } else if error != nil {
                        self.showSimpleErrorAlert(title: "Error", message: NSLocalizedString("alertErrorOnSingUpUser", comment: ""), buttonTitle: "Ok")
                    }
                })
            } else {
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else {
                    self.showSimpleErrorAlert(title: "Error", message: NSLocalizedString("alertErrorOnSingUpUser", comment: ""), buttonTitle: "Ok")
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

extension ProfileCreationPhotoViewController: GenericSuccessWhiteModalDelegate {
    func continueButton(_ viewController: GenericSuccessWhiteModalViewController) {
        self.navigationController?.pushViewController(ViewControllerFactory.homeTabBar(), animated: true)
    }
    
    func laterButton(_ viewController: GenericSuccessWhiteModalViewController) {
        self.navigationController?.pushViewController(ViewControllerFactory.homeTabBar(), animated: true)
    }
}
