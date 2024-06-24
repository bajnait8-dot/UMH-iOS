//
//  GiftDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 24/06/24.
//

import UIKit

class GiftDetailsViewController: UIViewController {
    
    @IBOutlet weak var lovedPersonToGift: UILabel!
    @IBOutlet weak var giftInformation: UILabel!
    @IBOutlet weak var reasonStackView: UIStackView!
    @IBOutlet weak var reasonLabel: UILabel!
    @IBOutlet weak var reasonTextField: UITextField!
    @IBOutlet weak var descriptionStack: UIStackView!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var descriptionTextField: UITextField!
    @IBOutlet weak var giftTypeStack: UIStackView!
    @IBOutlet weak var typeLabel: UILabel!
    @IBOutlet weak var typeTextField: UITextField!
    @IBOutlet weak var compliancelLabel: UILabel!
    @IBOutlet weak var complianceTextField: UITextField!
    @IBOutlet weak var urlStack: UIStackView!
    @IBOutlet weak var urlLabel: UILabel!
    @IBOutlet weak var urlTextField: UITextField!
    @IBOutlet weak var messageStack: UIStackView!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var messageTextView: UITextView!
    @IBOutlet weak var optionsStack: UIStackView!
    @IBOutlet weak var deleteOutlet: UIButton!
    @IBOutlet weak var backOutlet: UIButton!
    
    var viewModel: InformationListGenericViewModel?
    var giftID: String?
    var lovedPersonToGiftInfo: String?
    var giftType: String?
    var giftTypeDetailDescription: String?
    var giftToReason: String?
    var giftAccomplished: String?
    var giftDescription: String?
    var giftLinkURL: String?
    
    // Original values
    private var originalValuelovedPersonToGiftInfo: String?
    private var originalValuegiftType: String?
    private var originalValuegiftTypeDetailDescription: String?
    private var originalValuegiftToReason: String?
    private var originalValuegiftAccomplished: String?
    private var originalValuegiftDescription: String?
    private var originalValuegiftLinkURL: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        saveOriginalValues()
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
        if hasDataChanged() {
            self.showConfirmationAlert(title: NSLocalizedString("alertModifyDataTitle", comment: ""), message: NSLocalizedString("alertModifyDataMessage", comment: ""), confirmButtonTitle: NSLocalizedString("alertModifyDataButtonTitle", comment: ""), cancelButtonTitle: NSLocalizedString("alertModifyDataButtonCancelTitle", comment: ""), confirmActionHandler: {
                self.updateData()
            }, cancelAction: {
                self.hideLoader()
                self.navigationController?.popViewController(animated: true)
            })
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
}

extension GiftDetailsViewController {
    private func setupUI() {
        lovedPersonToGift.text = lovedPersonToGiftInfo
        reasonTextField.text = giftToReason
        descriptionTextField.text = giftTypeDetailDescription
        typeTextField.text = giftType
        complianceTextField.text = giftAccomplished
        urlTextField.text = giftLinkURL
        messageTextView.text = giftDescription
        giftInformation.text = NSLocalizedString("giftDetailsGiftInformation", comment: "")
        reasonLabel.text = NSLocalizedString("giftDetailsReason", comment: "")
        descriptionLabel.text = NSLocalizedString("giftDetailsDescripcion", comment: "")
        typeLabel.text = NSLocalizedString("giftDetailsType", comment: "")
        compliancelLabel.text = NSLocalizedString("giftDetailsReasonDescripcion", comment: "")
        urlLabel.text = NSLocalizedString("giftDetailsURL", comment: "")
        messageLabel.text = NSLocalizedString("giftDetailsMessage", comment: "")
        deleteOutlet.setTitle(NSLocalizedString("memberDetailsDelete", comment: ""), for: .normal)
        backOutlet.setTitle(NSLocalizedString("memberDetailsBack", comment: ""), for: .normal)
    }
    
    private func hasDataChanged() -> Bool {
        return lovedPersonToGift.text != originalValuelovedPersonToGiftInfo ||
               typeTextField.text != originalValuegiftType ||
               descriptionTextField.text != originalValuegiftTypeDetailDescription ||
               reasonTextField.text != originalValuegiftToReason ||
               complianceTextField.text != originalValuegiftAccomplished ||
               messageTextView.text != originalValuegiftDescription ||
               urlTextField.text != originalValuegiftLinkURL
    }
    
    private func updateData() {
        let updateLovedPersonToGift = lovedPersonToGift.text ?? ""
        let updateGiftType = typeTextField
            .text ?? ""
        let updateGiftTypeDetailDescription = descriptionTextField.text ?? ""
        let updateGiftToReason = reasonTextField.text ?? ""
        let updateGiftAccomplished = complianceTextField.text ?? ""
        let updateGiftLinkURL = urlTextField.text ?? ""
        let updateGiftDescription = messageTextView.text ?? ""
        viewModel?.updateGift(giftID: giftID ?? "", lovedPersonToGift: updateLovedPersonToGift, giftType: updateGiftType, giftTypeDetailDescription: updateGiftTypeDetailDescription, giftToReason: updateGiftToReason, giftAccomplished: updateGiftAccomplished, giftDescription: updateGiftDescription, giftLinkURL: updateGiftLinkURL, completion: { error in
            DispatchQueue.main.async {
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
        originalValuegiftType = giftType
        originalValuegiftTypeDetailDescription = giftTypeDetailDescription
        originalValuegiftToReason = giftToReason
        originalValuegiftAccomplished = giftAccomplished
        originalValuegiftDescription = giftDescription
        originalValuegiftLinkURL = giftLinkURL
    }
}
