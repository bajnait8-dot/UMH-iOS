//
//  GiftDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 24/06/24.
//

import UIKit

class GiftDetailsViewController: UIViewController {
    
    @IBOutlet weak var lovedPersonToGift: UILabel!
    @IBOutlet weak var reasonStackView: UIStackView!
    @IBOutlet weak var reasonLabel: UILabel!
    @IBOutlet weak var lovedPersonTextField: UMHCustomTextField!
    @IBOutlet weak var specialOcassionStack: UIStackView!
    @IBOutlet weak var specialOcassionLabel: UILabel!
    @IBOutlet weak var specialOcassionTextField: UMHCustomTextField!
    @IBOutlet weak var messageStack: UIStackView!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var messageTextView: UITextView!
    @IBOutlet weak var optionsStack: UIStackView!
    @IBOutlet weak var deleteOutlet: UIButton!
    @IBOutlet weak var backOutlet: UIButton!
    @IBOutlet weak var editButton: UIButton!
    @IBOutlet weak var changeFilesButton: UIButton!
    @IBOutlet weak var charactersCountLabel: UILabel!
    @IBOutlet weak var fileImageURL: UIImageView!
    
    var viewModel: InformationListGenericViewModel?
    
    // Retrieved values
    var giftID: String?
    var lovedPersonToGiftInfo: String?
    var giftSpecialOcassion: String?
    var giftDescription: String?
    var giftLinkURL: String?
    
    // Original values
    private var originalValuelovedPersonToGiftInfo: String?
    private var originalValuegiftSpecialOcassion: String?
    private var originalValuegiftDescription: String?
    private var originalValuegiftLinkURL: String?
    
    // Edit mode state
    private var isEditingMode = false
    
    // New image state
    private var selectedImage: UIImage?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        saveOriginalValues()
        setupUI()
        messageTextView.delegate = self
        updateCharacterCount()
        setEditingState(isEditing: false)
    }
    
    @IBAction func editAction(_ sender: Any) {
        isEditingMode.toggle()
        setEditingState(isEditing: isEditingMode)
        if !isEditingMode {
            updateData()
        }
    }
    
    @IBAction func changeFileButton(_ sender: Any) {
        showAlert()
    }
    
    @IBAction func deleteAction(_ sender: Any) {
        let alert = UIAlertController(title: NSLocalizedString("memberDetailsAreYouSureToDeleteWarning", comment: ""), message: NSLocalizedString("memberDetailsAreYouSureToDelete", comment: ""), preferredStyle: .alert)
        
        let yesAction = UIAlertAction(title: NSLocalizedString("memberDetailsmemberDetailsAreYouSureToDeleteYes", comment: ""), style: .destructive) { _ in
            self.deleteGift()
        }
        
        let noAction = UIAlertAction(title: NSLocalizedString("memberDetailsmemberDetailsAreYouSureToDeleteYesNo", comment: ""), style: .cancel, handler: nil)
        alert.addAction(yesAction)
        alert.addAction(noAction)
        present(alert, animated: true, completion: nil)
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension GiftDetailsViewController {
    private func setupUI() {
        lovedPersonToGift.text = "\(NSLocalizedString("giftToTitle", comment: ""))\(originalValuelovedPersonToGiftInfo ?? "")"
        lovedPersonTextField.text = lovedPersonToGiftInfo
        specialOcassionTextField.text = giftSpecialOcassion
        messageTextView.text = giftDescription
        if let url = URL(string: giftLinkURL ?? "") {
            fileImageURL.loadImage(from: url)
        }
        
        changeFilesButton.setTitle(NSLocalizedString("giftChangePhoto", comment: ""), for: .normal)
        messageLabel.text = NSLocalizedString("giftDetailsMessage", comment: "")
        specialOcassionLabel.text = NSLocalizedString("giftSpecialOcassion", comment: "")
        reasonLabel.text = NSLocalizedString("newGiftToBeLoved", comment: "")
        messageTextView.layer.cornerRadius = 20.0
        messageTextView.layer.backgroundColor = UIColor(hex: "#8C8C8C").cgColor
        
        deleteOutlet.setTitle(NSLocalizedString("memberDetailsDelete", comment: ""), for: .normal)
        backOutlet.setTitle(NSLocalizedString("memberDetailsBack", comment: ""), for: .normal)
    }
    
    private func showAlert() {
        let alert = UIAlertController(title: "Select file or image", message: "Choose the source of your file", preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: "Camera", style: .default, handler: { [weak self] _ in
            self?.getImage(fromSourceType: .camera)
        }))
        
        alert.addAction(UIAlertAction(title: "Photo Album", style: .default, handler: { [weak self] _ in
            self?.getImage(fromSourceType: .photoLibrary)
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
    
    private func updateCharacterCount() {
        let characterCount = messageTextView.text.count
        charactersCountLabel.text = "\(characterCount)/250"
    }
    
    private func hasDataChanged() -> Bool {
        return lovedPersonTextField.text != originalValuelovedPersonToGiftInfo || messageTextView.text != originalValuegiftDescription || selectedImage != nil
    }
    
    private func updateData() {
        showLoader()
        if let image = selectedImage {
            showLoader()
            viewModel?.firebaseManager.uploadFileToFirestore(content: image, storageBucket: Constants.FirestoreKeys.Buckets.savedImagesBucket) { success, url, error in
                self.hideLoader()
                if success, let url = url {
                    self.giftLinkURL = url
                    self.updateGiftDetails()
                } else {
                    self.hideLoader()
                    self.showSimpleErrorAlert(title: "Error", message: error?.localizedDescription ?? "Upload failed", buttonTitle: "Ok", okActionHandler: { _ in
                        self.dismiss(animated: true)
                    })
                }
            }
        } else {
            updateGiftDetails()
        }
    }
    
    private func updateGiftDetails() {
        let updateLovedPersonToGift = lovedPersonTextField.text ?? ""
        let updateGiftDescription = messageTextView.text ?? ""
        let specialOcassion = specialOcassionTextField.text ?? ""
        guard let url = giftLinkURL else { return }
        showLoader()
        viewModel?.updateGift(giftID: giftID ?? "", lovedPersonToGift: updateLovedPersonToGift, giftType: specialOcassion, giftDescription: updateGiftDescription, giftLinkURL: url, completion: { error in
            DispatchQueue.main.async {
                self.hideLoader()
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok", okActionHandler: { _ in
                        self.navigationController?.popViewController(animated: true)
                    })
                } else {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        })
    }
    
    private func deleteGift() {
        showLoader()
        viewModel?.deleteGift(giftID: giftID ?? "", completion: { error in
            DispatchQueue.main.async {
                self.hideLoader()
                if error != nil {
                    self.hideLoader()
                } else {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        })
    }
    
    private func saveOriginalValues() {
        originalValuelovedPersonToGiftInfo = lovedPersonToGiftInfo
        originalValuegiftSpecialOcassion = giftSpecialOcassion
        originalValuegiftDescription = giftDescription
        originalValuegiftLinkURL = giftLinkURL
    }
    
    private func setEditingState(isEditing: Bool) {
        lovedPersonTextField.isUserInteractionEnabled = isEditing
        specialOcassionTextField.isUserInteractionEnabled = isEditing
        messageTextView.isUserInteractionEnabled = isEditing
        changeFilesButton.isUserInteractionEnabled = isEditing
        editButton.setTitle(isEditing ? NSLocalizedString("profileSave", comment: "") : NSLocalizedString("profileEdit", comment: ""), for: .normal)
    }
}

extension GiftDetailsViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        updateCharacterCount()
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: text)
        return updatedText.count <= 250
    }
}

extension GiftDetailsViewController: UIDocumentPickerDelegate, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        self.dismiss(animated: true) {
            guard let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage else { return }
            self.fileImageURL.image = image
            self.selectedImage = image
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        self.dismiss(animated: true, completion: nil)
    }
}
