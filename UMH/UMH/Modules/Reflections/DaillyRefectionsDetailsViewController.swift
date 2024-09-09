//
//  DaillyRefectionsDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 31/01/24.
//

import UIKit
import Alamofire
import MobileCoreServices
import UniformTypeIdentifiers

class DaillyRefectionsDetailsViewController: UIViewController {
    
    @IBOutlet weak var titleHeader: UILabel!
    @IBOutlet weak var stackContainer: UIStackView!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var textView: UITextView!
    @IBOutlet weak var selectFiles: UIButton!
    @IBOutlet weak var back: UIButton!
    
    var viewModel: InformationListGenericViewModel?
    var noteID: String?
    var titleText: String?
    var message: String?
    var fileURL: String?
    
    // Original values
    var originalTitleText: String?
    var originalMessage: String?
    var originalFileURL: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        // Initialize original values
        originalTitleText = titleText
        originalMessage = message
        originalFileURL = fileURL
        
        titleHeader.text = titleText
        textView.text = message
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let fileURL = fileURL {
            checkFileTypeAndDisplay(fileURL: fileURL)
        }
    }
    
    @IBAction func selectFilesAction(_ sender: Any) {
        showAlert()
    }
    
    @IBAction func deleteAction(_ sender: Any) {
        let alert = UIAlertController(title: NSLocalizedString("memberDetailsAreYouSureToDeleteWarning", comment: ""), message: NSLocalizedString("memberDetailsAreYouSureToDelete", comment: ""), preferredStyle: .alert)
        
        let yesAction = UIAlertAction(title: NSLocalizedString("memberDetailsmemberDetailsAreYouSureToDeleteYes", comment: ""), style: .destructive) { _ in
            self.deleteNote()
        }
        
        let noAction = UIAlertAction(title: NSLocalizedString("memberDetailsmemberDetailsAreYouSureToDeleteYesNo", comment: ""), style: .cancel, handler: nil)
        alert.addAction(yesAction)
        alert.addAction(noAction)
        present(alert, animated: true, completion: nil)
    }
    
    @IBAction func backAction(_ sender: Any) {
        if hasDataChanged() {
            self.showConfirmationAlert(title: NSLocalizedString("alertModifyDataTitle", comment: ""), message: NSLocalizedString("alertModifyDataMessage", comment: ""), confirmButtonTitle: NSLocalizedString("alertModifyDataButtonTitle", comment: ""), cancelButtonTitle: NSLocalizedString("alertModifyDataButtonCancelTitle", comment: ""), confirmActionHandler: {
                self.updateAction()
            }, cancelAction: {
                self.hideLoader()
                self.navigationController?.popViewController(animated: true)
            })
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
}

extension DaillyRefectionsDetailsViewController {
    private func setupUI() {
        containerView.backgroundColor = UIColor(fromHex: "#D9D9D9")
        containerView.layer.cornerRadius = 20
        textView.backgroundColor = .clear
        textView.font = UIFont(name: "Inter", size: 12.0)
        textView.textColor = UIColor(fromHex: "#4A4A4A")
        textView.isEditable = false
        selectFiles.titleLabel?.font = UIFont(name: "Inter", size: 14.0)
        selectFiles.tintColor = UIColor(fromHex: "#4A4A4A")
        selectFiles.setTitle(NSLocalizedString("unfinishedTask", comment: ""), for: .normal)
        imageView.layer.cornerRadius = 20
        imageView.layer.masksToBounds = true
        stackContainer.setCustomSpacing(25, after: imageView)
        stackContainer.setCustomSpacing(13, after: selectFiles)
        
        titleHeader.text = titleText
        textView.text = message
    }
    
    private func updateAction() {
        let noteTitle = titleHeader.text
        let message = textView.text
        let fileURL = self.fileURL
        viewModel?.updateNote(noteID: noteID ?? "", noteTitle: noteTitle ?? "", noteMessage: message ?? "", noteFileURL: fileURL ?? "", completion: { error in
            DispatchQueue.main.async {
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        })
    }
    
    private func hasDataChanged() -> Bool {
        
        let currentMessage = textView.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let currentTitleText = titleHeader.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let currentFileURL = fileURL?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        let originalMessageTrimmed = originalMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let originalTitleTextTrimmed = originalTitleText?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let originalFileURLTrimmed = originalFileURL?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        return currentMessage != originalMessageTrimmed ||
               currentTitleText != originalTitleTextTrimmed ||
               currentFileURL != originalFileURLTrimmed
    }
    
    private func deleteNote() {
        showLoader()
        viewModel?.deleteNote(noteID: noteID ?? "", completion: { error in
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
    
    private func showOrhideElements(isHidden: Bool) {
        imageView.isHidden = isHidden
        selectFiles.isHidden = !isHidden
    }
    
    private func checkFileTypeAndDisplay(fileURL: String) {
        guard let url = URL(string: fileURL) else { return }
        
        AF.request(url).responseData { response in
            DispatchQueue.main.async {
                if let data = response.data, let mimeType = response.response?.mimeType {
                    if mimeType.starts(with: "image") {
                        self.imageView.image = UIImage(data: data)
                        self.showOrhideElements(isHidden: false)
                    } else {
                        self.showOrhideElements(isHidden: true)
                        self.promptToSaveFile(url: url)
                    }
                }
            }
        }
    }
    
    private func promptToSaveFile(url: URL) {
        let documentPicker = UIDocumentPickerViewController(forExporting: [url])
        documentPicker.delegate = self
        documentPicker.modalPresentationStyle = .formSheet
        self.present(documentPicker, animated: true, completion: nil)
    }
}

extension DaillyRefectionsDetailsViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate, UIDocumentPickerDelegate {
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
        guard let selectedURL = urls.first else { return }
        fileURL = selectedURL.absoluteString
        checkFileTypeAndDisplay(fileURL: selectedURL.absoluteString)
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        // Handle cancellation of document picker
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        self.dismiss(animated: true) {
            guard let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage else { return }
            self.imageView.image = image
            self.showOrhideElements(isHidden: false)
            self.fileURL = ""
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true, completion: nil)
        }
    }
}
