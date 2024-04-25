//
//  ProfileCreationPhotoViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 25/04/24.
//

import UIKit
import PhotosUI
import FirebaseStorage

class ProfileCreationPhotoViewController: UIViewController {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var selectFromGallery: UIButton!
    @IBOutlet weak var selfie: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var back: UIButton!
    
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
    
    @IBAction func continueAction(_ sender: Any) {
        navigationController?.pushViewController(ViewControllerFactory.homeTabBar(), animated: true)
    }
    
    @IBAction func backAction(_ sender: Any) {
        
    }
}

extension ProfileCreationPhotoViewController {
    private func setupUI() {
        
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
            savePhotoToGallery(image: pickedImage)
        }
        
        dismiss(animated: true, completion: nil)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        dismiss(animated: true, completion: nil)
    }
}

extension ProfileCreationPhotoViewController {
    private func savePhotoToGallery(image: UIImage) {
        PHPhotoLibrary.shared().performChanges({
            PHAssetChangeRequest.creationRequestForAsset(from: image)
        }) { success, error in
            if let error = error {
                // Error
            } else {
                // Success saving image on gallery
            }
        }
    }
    
    private func uploadImageToFirestore() {
        guard let imageData = selectedImage?.jpegData(compressionQuality: 0.8) else { return }
        let storageRef = Storage.storage().reference().child("images").child("profile_image.jpg")
        storageRef.putData(imageData, metadata: nil) { metadata, error in
            guard let _ = metadata else {
                print("Error while uploading image to firestore: \(error?.localizedDescription ?? "Unknown error")")
                return
            }
            print("Photo uploaded")
        }
    }
}
