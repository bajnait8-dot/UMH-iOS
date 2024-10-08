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
    @IBOutlet weak var firstTextField: UMHCustomTextField!
    @IBOutlet weak var secondStack: UIStackView!
    @IBOutlet weak var secondLabel: UILabel!
    @IBOutlet weak var secondTextField: UMHCustomTextField!
    @IBOutlet weak var sixthStack: UIStackView!
    @IBOutlet weak var sixthLabel: UILabel!
    @IBOutlet weak var sixthTextView: UITextView!
    @IBOutlet weak var selectFileButton: UIButton!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var charactersCountLabel: UILabel!
    @IBOutlet weak var imageViewer: UIImageView!
    
    private let giftCategoriesPickerView = UIPickerView()
    var viewModel: CardsAndNotesViewModel?
    var selectedImage: UIImage?
    private var fileURL: String?
    private var loaderView: UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        sixthTextView.delegate = self
        updateCharacterCount()
        setupBasicLoader()
        fetchCategories()
        updateContinueButtonState()
        giftCategoriesPickerView.delegate = self
        giftCategoriesPickerView.dataSource = self
        secondTextField.isEnabled = true
        secondTextField.inputView = giftCategoriesPickerView
    }
    
    @IBAction func selectFileAction(_ sender: Any) {
        showAlert()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        uploadGift()
    }
    
    @IBAction func backaction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension NewGiftViewController {
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        setupTapGesture()
        continueButton.layer.cornerRadius = 20.0
        sixthTextView.layer.cornerRadius = 25
        sixthTextView.textAlignment = .left
        sixthTextView.font = UIFont.systemFont(ofSize: 16)
        sixthTextView.layer.borderWidth = 2.0
        sixthTextView.layer.borderColor = UIColor(fromHex: "#EEEEF2").cgColor
        sixthTextView.text = ""
        sixthTextView.textContainerInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        titleHeader.text = NSLocalizedString("newGiftNewGiftTile", comment: "")
        firstLabel.text = NSLocalizedString("newGiftToBeLoved", comment: "")
        firstTextField.placeholder = NSLocalizedString("newGiftToBeLovedPlaceHolder", comment: "")
        secondLabel.text = NSLocalizedString("newGiftGiftType", comment: "")
        secondTextField.placeholder = NSLocalizedString("newGiftGiftTypePlaceholder", comment: "")
        sixthLabel.text = NSLocalizedString("newGiftDescriptionSecondElement", comment: "")
        selectFileButton.setTitle(NSLocalizedString("newGiftSelectFile", comment: ""), for: .normal)
        selectFileButton.titleLabel?.font = UIFont(name: "Inter", size: 12.0)
        selectFileButton.tintColor = UIColor(fromHex: "#4A4A4A")
        continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
        backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
    }
    
    private func fetchCategories() {
        viewModel?.getGiftCategories(completion: { error in
            DispatchQueue.main.async {
                if let error = error {
                    print(error)
                } else {
                    self.giftCategoriesPickerView.reloadAllComponents()
                }
            }
        })
    }
    
    private func setupTapGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc private func handleTap() {
        secondTextField.resignFirstResponder()
    }
    
    @objc func doneButtonPressed() {
        secondTextField.resignFirstResponder()
    }
    
    private func updateContinueButtonState() {
        continueButton.isEnabled = areFieldsFilled()
    }
    
    private func areFieldsFilled() -> Bool {
        let textFields = [firstTextField, secondTextField]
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
        showBasicLoader()
        if let selectedImage = selectedImage {
            viewModel?.firebaseManager.uploadImageToFirestore(image: selectedImage, storageBucket: Constants.FirestoreKeys.FirestoreStorageKeys.giftsPictures, completion: { success, photoURLString, error in
                self.hideBasicLoader()
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else if success, let photoURLString = photoURLString {
                    self.fileURL = photoURLString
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
        let giftDescripcion = sixthTextView.text ?? ""
        let fileURL = fileURL ?? ""
        showBasicLoader()
        viewModel?.addNewGift(lovedPersonToGift: lovedPerson, giftType: giftType, giftDescription: giftDescripcion, giftFileURL: fileURL, completion: { error in
            DispatchQueue.main.async {
                self.hideBasicLoader()
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        })
    }
    
    private func updateCharacterCount() {
        let currentLength = sixthTextView.text.count
        let remainingLength = 250 - currentLength
        charactersCountLabel.text = "\(remainingLength)/250"
    }
    
    private func setupBasicLoader() {
        loaderView = UIView(frame: UIScreen.main.bounds)
        loaderView?.backgroundColor = UIColor.white.withAlphaComponent(1.0)
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.center = loaderView!.center
        activityIndicator.startAnimating()
        loaderView?.addSubview(activityIndicator)
        UIApplication.shared.keyWindowInConnectedScenes?.addSubview(loaderView!)
        loaderView?.isHidden = true
    }
    
    private func showBasicLoader() {
        loaderView?.isHidden = false
    }
    
    private func hideBasicLoader() {
        loaderView?.isHidden = true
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
        
        self.fileURL = selectedURL.absoluteString
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        self.dismiss(animated: true) {
            guard let image = info[.originalImage] as? UIImage else { return }
            self.imageViewer.image = image
            self.selectedImage = image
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

extension NewGiftViewController: UITextViewDelegate {
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let newText = (textView.text as NSString).replacingCharacters(in: range, with: text)
        return newText.count <= 250
    }
    
    func textViewDidChange(_ textView: UITextView) {
        updateCharacterCount()
        updateContinueButtonState()
    }
}

extension NewGiftViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView == giftCategoriesPickerView {
            return viewModel?.giftsCategories.count ?? 0
        }
        return 0
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView == giftCategoriesPickerView {
            return viewModel?.giftsCategories[row]
        }
        return nil
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == giftCategoriesPickerView {
            secondTextField.text = viewModel?.giftsCategories[row]
        }
    }
}
