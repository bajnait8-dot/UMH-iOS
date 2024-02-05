//
//  DaillyRefectionsDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 31/01/24.
//

import UIKit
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

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func selectFilesAction(_ sender: Any) {
        showAlert()
    }
    
    @IBAction func backAction(_ sender: Any) {
        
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
    }
    
    private func showOrhideElements(isHidden: Bool) {
        imageView.isHidden = isHidden
        selectFiles.isHidden = !isHidden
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
            let imageViewerVC = ViewControllerFactory.imageViewer(image: image)
            self.navigationController?.pushViewController(imageViewerVC, animated: true)
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
}

