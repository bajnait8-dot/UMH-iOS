//
//  NewNoteViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 30/01/24.
//

import UIKit
import MobileCoreServices
import UniformTypeIdentifiers

class NewNoteViewController: UIViewController {
    
    @IBOutlet weak var titleHeader: UILabel!
    @IBOutlet weak var titleStack: UIStackView!
    @IBOutlet weak var titleLabelInStack: UILabel!
    @IBOutlet weak var titleTextField: UMHCustomTextField!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var descriptionTextView: UITextView!
    @IBOutlet weak var addfileButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    var viewModel: CardsAndNotesViewModel?
    var selectedContent: Any?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func addFileAction(_ sender: Any) {
        showAlert()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        if areFieldsFilled() {
            addNewNote()
        } else {
            self.showSimpleErrorAlert(title: "Error", message: "You have fields empty", buttonTitle: "Ok")
        }
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension NewNoteViewController {
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        continueButton.layer.cornerRadius = 20.0
        descriptionTextView.layer.cornerRadius = 25
        descriptionTextView.textAlignment = .left
        descriptionTextView.font = UIFont.systemFont(ofSize: 16)
        descriptionTextView.textContainerInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        descriptionTextView.layer.borderWidth = 2.0
        descriptionTextView.layer.borderColor = UIColor(fromHex: "#EEEEF2").cgColor
        descriptionTextView.text = "\n"
    }
    
    private func areFieldsFilled() -> Bool {
        guard let titleText = titleTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !titleText.isEmpty else {
            return false
        }
        
        let descriptionText = descriptionTextView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        return !descriptionText.isEmpty
    }
    
    private func addNewNote() {
        if let content = selectedContent {
            showLoader()
            viewModel?.firebaseManager.uploadFileToFirestore(content: content, storageBucket: Constants.FirestoreKeys.Buckets.savedImagesBucket) { success, url, error in
                if success, let url = url {
                    self.saveNote(fileURL: url, completion: { error in
                        self.hideLoader()
                        DispatchQueue.main.async {
                            if let error = error {
                                self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok", okActionHandler: { _ in
                                    self.addNewNote()
                                })
                            } else {
                                self.hideLoader()
                                self.navigationController?.popViewController(animated: true)
                            }
                        }
                    })
                } else {
                    self.hideLoader()
                    self.showSimpleErrorAlert(title: "Error", message: error?.localizedDescription ?? "Upload failed", buttonTitle: "Ok", okActionHandler: { _ in
                        self.dismiss(animated: true)
                    })
                }
            }
        } else {
            self.saveNote(fileURL: "", completion: { error in
                DispatchQueue.main.async {
                    self.hideLoader()
                    if let error = error {
                        self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok", okActionHandler: { _ in
                            self.dismiss(animated: true)
                        })
                    } else {
                        self.navigationController?.popViewController(animated: true)
                    }
                }
            })
        }
    }
    
    private func saveNote(fileURL: String, completion: @escaping (Error?) -> Void) {
        let noteTitle = titleTextField.text ?? ""
        let noteMessage = descriptionTextView.text ?? ""
        viewModel?.addNewNote(noteTitle: noteTitle, noteMessage: noteMessage, noteFileURL: fileURL, completion: { error in
            if let error = error {
                completion(error)
            } else {
                completion(nil)
            }
        })
    }
}

extension NewNoteViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate, UIDocumentPickerDelegate {
    private func showAlert() {
        let alert = UIAlertController(title: "Select file or image", message: "Choose the source of your file", preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "Camera", style: .default, handler: { _ in
            self.getImage(fromSourceType: .camera)
        }))
        
        alert.addAction(UIAlertAction(title: "Photo Album", style: .default, handler: { _ in
            self.getImage(fromSourceType: .photoLibrary)
        }))
        
        alert.addAction(UIAlertAction(title: "iCloud Drive", style: .default, handler: { _ in
            self.showDocumentPicker()
        }))
        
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
        guard let selectedURL = urls.first else { return }
        selectedContent = selectedURL
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        // Handle cancellation of document picker
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        self.dismiss(animated: true) {
            guard let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage else { return }
            self.selectedContent = image
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
}
