//
//  NewCardViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 22/01/24.
//

import UIKit
import PhotosUI
import CoreData
import MobileCoreServices
import UniformTypeIdentifiers

class NewCardViewController: UIViewController {
    
    @IBOutlet weak var newCardHeader: UILabel!
    @IBOutlet weak var cardForLabel: UILabel!
    @IBOutlet weak var cardTextView: UITextView!
    @IBOutlet weak var addfileButton: UIButton!
    @IBOutlet weak var charactersCountLabel: UILabel!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var notNowButton: UIButton!
    
    var viewModel: CardsAndNotesViewModel?
    var cardTitle: String?
    var cardDestinationName: String?
    var selectedImage: UIImage?
    var managedObjectContext: NSManagedObjectContext?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        cardTextView.delegate = self
        setupUI()
        
        if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
            managedObjectContext = appDelegate.persistentContainer.viewContext
        }
    }
    
    @IBAction func addFileAction(_ sender: Any) {
        showAlert()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        if let cardText = cardTextView.text?.trimmingCharacters(in: .whitespacesAndNewlines), !cardText.isEmpty {
            uploadInformation()
        } else {
            self.showSimpleErrorAlert(title: "Error", message: "You have fields empty", buttonTitle: "Ok")
        }
    }
    
    @IBAction func notNowAction(_ sender: Any) {
        backToCardsLists()
    }
}

extension NewCardViewController {
    private func setupUI() {
        self.hideKeyboardWhenTappedAround()
        continueButton.layer.cornerRadius = 20
        notNowButton.tintColor = UIColor(fromHex: "#1B1B3A")
        cardTextView.layer.cornerRadius = 25
        cardTextView.textAlignment = .left
        cardTextView.font = UIFont.systemFont(ofSize: 16)
        cardTextView.textContainerInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        cardTextView.layer.borderWidth = 2.0
        cardTextView.layer.borderColor = UIColor(fromHex: "#EEEEF2").cgColor
        cardTextView.text = "\n"
        charactersCountLabel.text = "0/250"
        newCardHeader.text = NSLocalizedString("yourCardsMainTitle", comment: "")
        cardForLabel.text = NSLocalizedString("yourCardsCardFor", comment: "")
        continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
        notNowButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
        addfileButton.setTitle(NSLocalizedString("yourCardsAddFile", comment: ""), for: .normal)
    }
    
    private func uploadInformation() {
        if let selectedImage = selectedImage {
            viewModel?.firebaseManager.uploadImageToFirestore(image: selectedImage, storageBucket: Constants.FirestoreKeys.FirestoreStorageKeys.profilePictures, completion: { success, photoURLString, error in
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else if success, let photoURLString = photoURLString {
                    guard let description = self.cardTextView.text else { return }
                    self.continueUploadingInformationProcess(cardTitle: self.cardTitle ?? "", cardFamiliar: self.cardDestinationName ?? "", cardFileURL: photoURLString, cardMessage: description, completion: { error in
                        if let error = error {
                            self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok", okActionHandler: { _ in
                                self.uploadInformation()
                            })
                        } else {
                            self.saveCardToCoreData(cardTitle: self.cardTitle ?? "", cardFamiliar: self.cardDestinationName ?? "", cardFileURL: photoURLString, cardMessage: description)
                            self.backToCardsLists()
                        }
                    })
                } else {
                    self.showSimpleErrorAlert(title: "Error", message: "Failed to upload photo", buttonTitle: "Ok")
                }
            })
        } else {
            guard let description = cardTextView.text else { return }
            self.continueUploadingInformationProcess(cardTitle: cardTitle ?? "", cardFamiliar: cardDestinationName ?? "", cardFileURL: "", cardMessage: description, completion: { error in
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok", okActionHandler: { _ in
                        self.uploadInformation()
                    })
                } else {
                    self.saveCardToCoreData(cardTitle: self.cardTitle ?? "", cardFamiliar: self.cardDestinationName ?? "", cardFileURL: "", cardMessage: description)
                    self.backToCardsLists()
                }
            })
        }
    }

    private func saveCardToCoreData(cardTitle: String, cardFamiliar: String, cardFileURL: String?, cardMessage: String) {
        guard let context = managedObjectContext else { return }
        let uid = viewModel?.firebaseManager.auth.currentUser?.uid
        let card = OfflineLetter(context: context)
        card.title = cardTitle
        card.destinationName = cardFamiliar
        card.fileURL = cardFileURL
        card.message = cardMessage
        card.uid = uid

        do {
            try managedObjectContext?.save()
        } catch {
            print("Failed to save card: \(error.localizedDescription)")
        }
    }
    
    private func continueUploadingInformationProcess(cardTitle: String, cardFamiliar: String, cardFileURL: String?, cardMessage: String, completion: @escaping (Error?) -> Void) {
        viewModel?.addNewCard(cardTitle: cardTitle, cardFamiliar: cardFamiliar, cardFileURL: cardFileURL, cardMessage: cardMessage, completion: { error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(error)
                } else {
                    completion(nil)
                }
            }
        })
    }
    
    private func backToCardsLists() {
        if let viewControllers = navigationController?.viewControllers {
            for viewController in viewControllers {
                if let viewControllerB = viewController as? InformationListGenericViewController {
                    navigationController?.popToViewController(viewControllerB, animated: true)
                    break
                }
            }
        }
    }
}

extension NewCardViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        let currentCount = textView.text.count
        charactersCountLabel.text = "\(currentCount)/250"
        if currentCount > 250 {
            let index = textView.text.index(textView.text.startIndex, offsetBy: 250)
            textView.text = String(textView.text.prefix(upTo: index))
            charactersCountLabel.text = "250/250"
        }
    }
}

extension NewCardViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate, UIDocumentPickerDelegate {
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
            let imageViewerVC = ViewControllerFactory.imageViewer(image: image, completion: { downloadUFL in
                print(downloadUFL ?? "")
            })
            self.navigationController?.pushViewController(imageViewerVC, animated: true)
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
}

extension NewCardViewController: PHPickerViewControllerDelegate {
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
