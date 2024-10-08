//
//  NewTaskViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 31/01/24.
//

import UIKit
import MobileCoreServices
import UniformTypeIdentifiers

class NewTaskViewController: UIViewController {
    
    @IBOutlet weak var titleHeader: UILabel!
    @IBOutlet weak var titleStack: UIStackView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var titleTextField: UMHCustomTextField!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var descriptionStack: UIStackView!
    @IBOutlet weak var containerDescription: UIView!
    @IBOutlet weak var descriptionTextView: UITextView!
    @IBOutlet weak var selectFilesButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    var viewModel: CardsAndNotesViewModel?
    private var fileURL: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTextChangeObservers()
    }
    
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        backButton.setTitleColor(UIColor(fromHex: "#273B80"), for: .normal)
        containerDescription.backgroundColor = UIColor.white
        containerDescription.layer.cornerRadius = 20
        descriptionTextView.backgroundColor = .clear
        descriptionTextView.font = UIFont(name: "Inter", size: 12.0)
        selectFilesButton.tintColor = UIColor(fromHex: "#4A4A4A")
        descriptionTextView.layer.cornerRadius = 20.0
        descriptionTextView.layer.borderWidth = 2.0
        descriptionTextView.layer.borderColor = UIColor(fromHex: "#EEEEF2").cgColor
        descriptionTextView.text = ""
        titleHeader.text = NSLocalizedString("newTaskTitleHeader", comment: "")
        titleLabel.text = NSLocalizedString("newTaskTitleLabel", comment: "")
        descriptionLabel.text = NSLocalizedString("newTaskDetailLabel", comment: "")
        selectFilesButton.setTitle(NSLocalizedString("newTaskSelectFile", comment: ""), for: .normal)
        continueButton.layer.cornerRadius = 20.0
        continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
        backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
        
        
        continueButton.isEnabled = false
    }
    
    private func setupTextChangeObservers() {
        titleTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        descriptionTextView.delegate = self
    }
    
    @objc private func textFieldDidChange(_ textField: UITextField) {
        updateContinueButtonState()
    }
    
    private func updateContinueButtonState() {
        let titleText = titleTextField.text ?? ""
        let descriptionText = descriptionTextView.text ?? ""
        continueButton.isEnabled = !titleText.isEmpty && !descriptionText.isEmpty
    }
    
    @IBAction func selectFilesAction(_ sender: Any) {
        showAlert()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        addNewTask()
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    private func addNewTask() {
        let title = titleTextField.text ?? ""
        let message = descriptionTextView.text ?? ""
        let fileURL = fileURL ?? ""
        showLoader()
        viewModel?.addNewTask(taskTitle: title, taskMessage: message, taskFileURL: fileURL, taskCompleted: false, completion: { error in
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

extension NewTaskViewController {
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
            imagePickerController.delegate = self as? UIImagePickerControllerDelegate & UINavigationControllerDelegate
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
                guard let url = downloadURL else { return }
                self.fileURL = downloadURL
            })
            self.navigationController?.pushViewController(imageViewerVC, animated: true)
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
}

extension NewTaskViewController: UIDocumentPickerDelegate {
    
}

extension NewTaskViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        updateContinueButtonState()
    }
}
