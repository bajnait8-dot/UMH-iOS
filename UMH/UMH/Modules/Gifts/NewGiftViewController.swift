//
//  NewGiftViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 29/01/24.
//

import UIKit
import PhotosUI
import MobileCoreServices
import UniformTypeIdentifiers

class NewGiftViewController: UIViewController {
    
    @IBOutlet weak var titleHeader: UILabel!
    @IBOutlet weak var firstStack: UIStackView!
    @IBOutlet weak var firstLabel: UILabel!
    @IBOutlet weak var firstTextField: UITextField!
    @IBOutlet weak var secondStack: UIStackView!
    @IBOutlet weak var secondLabel: UILabel!
    @IBOutlet weak var secondTextField: UITextField!
    @IBOutlet weak var thirdStack: UIStackView!
    @IBOutlet weak var thirdLabel: UILabel!
    @IBOutlet weak var thirdTextField: UITextField!
    @IBOutlet weak var fourhtStack: UIStackView!
    @IBOutlet weak var fourthLabel: UILabel!
    @IBOutlet weak var fourthTextField: UITextField!
    @IBOutlet weak var fifthStack: UIStackView!
    @IBOutlet weak var fifthLabel: UILabel!
    @IBOutlet weak var fifthTextField: UITextField!
    @IBOutlet weak var sixthStack: UIStackView!
    @IBOutlet weak var sixthLabel: UILabel!
    @IBOutlet weak var sixthTextView: UITextView!
    @IBOutlet weak var selectFileButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    var viewModel: CardsAndNotesViewModel?
    var selectedImage: UIImage?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func selectFileAction(_ sender: Any) {
        showAlert()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        if areFieldsFilled() {
            uploadGift()
        } else {
            self.showSimpleErrorAlert(title: "Error", message: "You have fields empty", buttonTitle: "Ok")
        }
    }
    
    @IBAction func backaction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension NewGiftViewController {
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        continueButton.layer.cornerRadius = 20.0
        sixthTextView.layer.cornerRadius = 25
        sixthTextView.textAlignment = .left
        sixthTextView.font = UIFont.systemFont(ofSize: 16)
        sixthTextView.layer.borderWidth = 2.0
        sixthTextView.layer.borderColor = UIColor(fromHex: "#EEEEF2").cgColor
        sixthTextView.text = "\n"
        sixthTextView.textContainerInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        titleHeader.text = NSLocalizedString("newGiftNewGiftTile", comment: "")
        firstLabel.text = NSLocalizedString("newGiftToBeLoved", comment: "")
        firstTextField.placeholder = NSLocalizedString("newGiftToBeLovedPlaceHolder", comment: "")
        secondLabel.text = NSLocalizedString("newGiftGiftType", comment: "")
        secondTextField.placeholder = NSLocalizedString("newGiftGiftTypePlaceholder", comment: "")
        thirdLabel.text = NSLocalizedString("newGiftGiftFirstDescription", comment: "")
        thirdTextField.placeholder = NSLocalizedString("newGiftGiftFirstDescriptionPlaceholder", comment: "")
        fourthLabel.text = NSLocalizedString("newGiftReason", comment: "")
        fourthTextField.placeholder = NSLocalizedString("newGiftReasonPlaceholder", comment: "")
        fifthLabel.text = NSLocalizedString("newGiftCompliance", comment: "")
        fifthTextField.placeholder = NSLocalizedString("newGiftCompliancePlaceholder", comment: "")
        sixthLabel.text = NSLocalizedString("newGiftDescriptionSecondElement", comment: "")
        selectFileButton.setTitle(NSLocalizedString("newGiftSelectFile", comment: ""), for: .normal)
        selectFileButton.titleLabel?.font = UIFont(name: "Inter", size: 12.0)
        selectFileButton.tintColor = UIColor(fromHex: "#4A4A4A")
        continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
        backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
    }
    
    private func areFieldsFilled() -> Bool {
        let textFields = [firstTextField, secondTextField, thirdTextField, fourthTextField, fifthTextField]
        let allTextFieldsFilled = textFields.allSatisfy { textField in
            guard let text = textField?.text?.trimmingCharacters(in: .whitespacesAndNewlines) else {
                return false
            }
            return !text.isEmpty
        }
        
        let sixthTextViewFilled = !sixthTextView.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        
        return allTextFieldsFilled && sixthTextViewFilled
    }
    
    private func uploadGift() {
        if let selectedImage = selectedImage {
            viewModel?.firebaseManager.uploadImageToFirestore(image: selectedImage, storageBucket: Constants.FirestoreKeys.FirestoreStorageKeys.giftsPictures, completion: { success, photoURLString, error in
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else if success, let photoURLString = photoURLString {
                    self.continueUploadingInformation(photoURL: photoURLString)
                }
            })
        } else {
            self.continueUploadingInformation(photoURL: "No URL")
        }
    }
    
    private func continueUploadingInformation(photoURL: String?) {
        let lovedPerson = firstTextField.text ?? ""
        let giftType = secondTextField.text ?? ""
        let giftTypeDetailDescription = thirdTextField.text ?? ""
        let giftToReason = fourthTextField.text ?? ""
        let giftAccomplished = fifthTextField.text ?? ""
        let giftDescripcion = sixthTextView.text ?? ""
        showLoader()
        viewModel?.addNewGift(lovedPersonToGift: lovedPerson, giftType: giftType, giftTypeDetailDescription: giftTypeDetailDescription, giftToReason: giftToReason, giftAccomplished: giftAccomplished, giftDescription: giftDescripcion, giftLinkURL: photoURL, completion: { error in
            DispatchQueue.main.async {
                self.hideLoader()
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        })
    }
}

extension NewGiftViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate, UIDocumentPickerDelegate {
    private func showAlert() {
        let alert = UIAlertController(title: "Select file or image", message: "Choose the source of your file", preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "Camera", style: .default, handler: {(action: UIAlertAction) in
            self.getImage(fromSourceType: .camera)
        }))
        
        alert.addAction(UIAlertAction(title: "Photo Album", style: .default, handler: {(action: UIAlertAction) in
            self.getImage(fromSourceType: .photoLibrary)
        }))
        
        alert.addAction(UIAlertAction(title: "iCloud Drive", style: .default, handler: {(action: UIAlertAction) in
            self.showDocumentPicker()
        }))
        
        let separatorView = UIView(frame: CGRect(x: 0, y: 0, width: alert.view.frame.size.width, height: 0.5))
        separatorView.backgroundColor = .gray
        alert.view.addSubview(separatorView)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }

    private func getImage(fromSourceType sourceType: UIImagePickerController.SourceType) {
        if UIImagePickerController.isSourceTypeAvailable(sourceType) {
            let imagePickerController = UIImagePickerController()
            imagePickerController.delegate = self
            imagePickerController.sourceType = sourceType
            self.present(imagePickerController, animated: true, completion: nil)
        }
    }

    private func showDocumentPicker() {
        let documentPicker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.item], asCopy: true)
        documentPicker.delegate = self
        documentPicker.modalPresentationStyle = .formSheet
        self.present(documentPicker, animated: true, completion: nil)
    }

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let selectedURL = urls.first, selectedURL.pathExtension.lowercased() == "pdf" else { return }
        let pdfViewerVC = ViewControllerFactory.pdfViewer(url: selectedURL)
        if let navigationController = self.navigationController {
            navigationController.pushViewController(pdfViewerVC, animated: true)
        } else {
            let navController = UINavigationController(rootViewController: pdfViewerVC)
            navController.modalPresentationStyle = .fullScreen
            self.present(navController, animated: true, completion: nil)
        }
    }

    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        // Handle cancellation of document picker
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        self.dismiss(animated: true) {
            guard let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage else { return }
            let imageViewerVC = ViewControllerFactory.imageViewer(image: image, completion: {  downloadURL in
                print(downloadURL ?? "")
            })
            self.navigationController?.pushViewController(imageViewerVC, animated: true)
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
}

extension NewGiftViewController: PHPickerViewControllerDelegate {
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
                    }
                }
            }
        }
    }
}
