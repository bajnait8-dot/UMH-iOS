//
//  TaskDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 31/01/24.
//

import UIKit
import MobileCoreServices
import UniformTypeIdentifiers

class TaskDetailsViewController: UIViewController {
    
    @IBOutlet weak var taskTitle: UILabel!
    @IBOutlet weak var taskDescription: UILabel!
    @IBOutlet weak var taskImageView: UIImageView!
    @IBOutlet weak var taskDetaillabel: UILabel!
    @IBOutlet weak var taskTextView: UITextView!
    @IBOutlet weak var completionButton: UIButton!
    @IBOutlet weak var completionLabel: UILabel!
    @IBOutlet weak var selectFileButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func completionAction(_ sender: Any) {
        
    }
    
    @IBAction func selectAction(_ sender: Any) {
        showAlert()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        
    }
}

extension TaskDetailsViewController {
    private func setupUI() {
        taskImageView.layer.cornerRadius = 20
        taskImageView.layer.masksToBounds = true
        continueButton.layer.cornerRadius = 20.0
    }
}

extension TaskDetailsViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate, UIDocumentPickerDelegate {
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
