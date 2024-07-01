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
    
    // Outlets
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
    
    // Color for the completion button
    private let checkColor = UIColor(named: "#1B1B3A") ?? .black
    var viewModel: CardsAndNotesViewModel?
    private var originalTaskID: String?
    private var originalTaskTitle: String?
    private var originalTaskDescription: String?
    private var originalTaskDate: String?
    private var originalTaskFileURL: String?
    private var originalTaskCompleted: Bool?
    
    // Retrieve values
    var taskID: String?
    var taskTitleFromService: String?
    var taskDescriptionFromService: String?
    var taskDate: String?
    var taskFileURL: String?
    var taskDoneFileURL: String?
    var taskCompleted: Bool? {
        didSet {
            updateCompletionButtonAppearance()
            print("taskCompleted: \(taskCompleted ?? false)")
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        downloadImage()
        saveOriginalValues()
    }
    
    @IBAction func completionAction(_ sender: Any) {
        if let currentTaskCompleted = taskCompleted {
            taskCompleted = !currentTaskCompleted
        } else {
            taskCompleted = true
        }
    }
    
    @IBAction func selectAction(_ sender: Any) {
        showAlert()
    }
    
    @IBAction func deleteAction(_ sender: Any) {
        let alert = UIAlertController(title: NSLocalizedString("memberDetailsAreYouSureToDeleteWarning", comment: ""), message: NSLocalizedString("memberDetailsAreYouSureToDelete", comment: ""), preferredStyle: .alert)
        
        let yesAction = UIAlertAction(title: NSLocalizedString("memberDetailsmemberDetailsAreYouSureToDeleteYes", comment: ""), style: .destructive) { _ in
            self.deleteTask()
        }
        
        let noAction = UIAlertAction(title: NSLocalizedString("memberDetailsmemberDetailsAreYouSureToDeleteYesNo", comment: ""), style: .cancel, handler: nil)
        
        alert.addAction(yesAction)
        alert.addAction(noAction)
        
        present(alert, animated: true, completion: nil)
    }
    
    @IBAction func backAction(_ sender: Any) {
        if checkForChanges() {
            viewModel?.updateTask(taskID: taskID ?? "", taskCompleted: taskCompleted ?? false, taskDescription: taskDescriptionFromService ?? "", taskName: taskTitleFromService ?? "", taskFileURL: taskFileURL ?? "", taskDoneFileURL: taskDoneFileURL, completion: { error in
                DispatchQueue.main.async {
                    if let error = error {
                        self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                    } else {
                        self.navigationController?.popViewController(animated: true)
                    }
                }
            })
        } else {
            self.navigationController?.popViewController(animated: true)
        }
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
        
        taskTitle.text = NSLocalizedString("taskDetailsTitle", comment: "")
        taskDetaillabel.text = NSLocalizedString("taskDetailsDetail", comment: "")
        completionLabel.text = NSLocalizedString("taskDetailsMarkHasDone", comment: "")
        selectFileButton.setTitle(NSLocalizedString("taskDetailsSelectFile", comment: ""), for: .normal)
        backOutlet.setTitle(NSLocalizedString("taskDetailsBack", comment: ""), for: .normal)
        taskCompletedOutletLabel.text = NSLocalizedString("taskDetailsDone", comment: "")
        deleteOutlet.setTitle(NSLocalizedString("taskDetailsDelete", comment: ""), for: .normal)
        taskImageView.layer.cornerRadius = 20
        taskdefaultImageView.layer.cornerRadius = 20
        
        let currentDate = Date()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yyyy"
        let formattedDate = dateFormatter.string(from: currentDate)
        taskCompletedDateLabel.text = formattedDate
    }
    
    private func deleteTask() {
        showLoader()
        viewModel?.deleteTask(taskID: taskID ?? "", completion: { error in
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
    
    private func saveOriginalValues() {
        originalTaskID = taskID
        originalTaskTitle = taskTitleFromService
        originalTaskDescription = taskDescriptionFromService
        originalTaskDate = taskDate
        originalTaskFileURL = taskFileURL
        originalTaskCompleted = taskCompleted
    }
    
    private func checkForChanges() -> Bool {
        let changesDict: [String: Bool] = [
            "Task ID": taskID != originalTaskID,
            "Task Title": taskTitleFromService != originalTaskTitle,
            "Task Description": taskDescriptionFromService != originalTaskDescription,
            "Task Date": taskDate != originalTaskDate,
            "Task File URL": taskFileURL != originalTaskFileURL,
            "Task Completion status": taskCompleted != originalTaskCompleted
        ]
        
        let changes = changesDict.filter { $0.value }.map { "\($0.key) changed" }
        if changes.isEmpty {
            print("No changes detected")
            return false
        } else {
            changes.forEach { print($0) }
            return true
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
            // Handle other file types if necessary
        }
    }

    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        // Handle document picker cancellation
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true) {
            if let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
                let imageViewerVC = ViewControllerFactory.imageViewer(image: image) { downloadURL in
                    if let url = downloadURL {
                        self.taskFileURL = url
                    }
                }
                self.navigationController?.pushViewController(imageViewerVC, animated: true)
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
