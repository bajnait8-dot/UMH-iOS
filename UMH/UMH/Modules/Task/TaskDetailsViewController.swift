//
//  TaskDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 31/01/24.
//

import UIKit
import Alamofire
import MobileCoreServices
import UniformTypeIdentifiers

class TaskDetailsViewController: UIViewController {
    
    @IBOutlet weak var taskTitle: UILabel!
    @IBOutlet weak var taskDescription: UILabel!
    @IBOutlet weak var taskdefaultImageView: UIImageView!
    @IBOutlet weak var taskDetaillabel: UILabel!
    @IBOutlet weak var taskTextView: UITextView!
    @IBOutlet weak var completionButton: UIButton!
    @IBOutlet weak var completionLabel: UILabel!
    @IBOutlet weak var selectFileButton: UIButton!
    @IBOutlet weak var taskImageView: UIImageView!
    @IBOutlet weak var deleteOutlet: UIButton!
    @IBOutlet weak var backOutlet: UIButton!
    @IBOutlet weak var taskCompletedOutletLabel: UILabel!
    @IBOutlet weak var taskCompletedDateLabel: UILabel!
    
    // Retrieve values
    var taskID: String?
    var taskTitleFromService: String?
    var taskDescriptionFromService: String?
    var taskDate: String?
    var taskFileURL: String?
    var taskCompleted: Bool? {
        didSet {
            updateCompletionButtonAppearance()
        }
    }
    
    private let checkColor = UIColor(named: "#1B1B3A") ?? .black
    private var isCheckBoxChecked = false {
        didSet {
            updateCheckBoxAppearance()
            updateContinueButtonState()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        downloadImage()
    }
    
    @IBAction func completionAction(_ sender: Any) {
        
    }
    
    @IBAction func selectAction(_ sender: Any) {
        showAlert()
    }
    
    @IBAction func deleteAction(_ sender: Any) {
        
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension TaskDetailsViewController {
    private func setupUI() {
        taskImageView.layer.cornerRadius = 20
        taskImageView.isHidden = true
        taskCompletedOutletLabel.isHidden = true
        taskCompletedDateLabel.isHidden = true
        taskImageView.layer.masksToBounds = true
        taskDescription.text = taskTitleFromService
        taskTextView.text = taskDescriptionFromService
        
        completionButton.layer.borderColor = UIColor(named: "#1B1B3A")?.cgColor
        completionButton.layer.borderWidth = 2.0
        completionButton.layer.cornerRadius = 6.0
        completionButton.layer.masksToBounds = true

        updateCompletionButtonAppearance()
    }
    
    private func updateCheckBoxAppearance() {
        if isCheckBoxChecked {
            completionButton.backgroundColor = checkColor
        } else {
            completionButton.backgroundColor = UIColor.clear
        }
    }
    
    private func updateContinueButtonState() {
        completionButton.backgroundColor = UIColor(named: "UMHMidnightBlue")
    }
    
    private func updateCompletionButtonAppearance() {
        guard let completionButton = completionButton else {
            return
        }
        
        if let taskCompleted = taskCompleted, taskCompleted {
            completionButton.backgroundColor = checkColor
            completionButton.layer.borderColor = UIColor.clear.cgColor
            completionButton.setTitleColor(.white, for: .normal)
        } else {
            completionButton.backgroundColor = .clear
            completionButton.layer.borderColor = checkColor.cgColor
            completionButton.setTitleColor(checkColor, for: .normal)
        }
    }
    
    private func downloadImage() {
        guard let urlString = taskFileURL, let url = URL(string: urlString) else {
            return
        }
        AF.request(url).responseData { response in
            if let data = response.data, let image = UIImage(data: data) {
                DispatchQueue.main.async {
                    self.taskdefaultImageView.image = image
                }
            }
        }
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
        guard let selectedURL = urls.first else { return }
        if selectedURL.pathExtension.lowercased() == "pdf" {
            self.taskImageView.isHidden = true
            self.taskCompletedOutletLabel.isHidden = true
            self.taskCompletedDateLabel.isHidden = true
        } else {
            // Manejar otros tipos de archivos si es necesario
        }
    }

    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        // Manejar la cancelación del selector de documentos
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true) {
            if let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
                self.taskImageView.isHidden = false
                self.taskImageView.image = image
                self.taskCompletedOutletLabel.isHidden = false
                self.taskCompletedDateLabel.isHidden = false
            }
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
}
