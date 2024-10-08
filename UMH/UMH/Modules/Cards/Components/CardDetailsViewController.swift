//
//  CardDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 23/06/24.
//

import UIKit

class CardDetailsViewController: UIViewController {
    
    @IBOutlet weak var cardFamiliar: UILabel!
    @IBOutlet weak var cardDetailsOutlet: UILabel!
    @IBOutlet weak var cardTitleStack: UIStackView!
    @IBOutlet weak var titleOutlet: UILabel!
    @IBOutlet weak var titleTextField: UMHCustomTextField!
    @IBOutlet weak var linkStack: UIStackView!
    @IBOutlet weak var urlOutlet: UILabel!
    @IBOutlet weak var urlTextField: UMHCustomTextField!
    @IBOutlet weak var messageStack: UIStackView!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var messageTextView: UITextView!
    @IBOutlet weak var deleteOutlet: UIButton!
    @IBOutlet weak var backOutlet: UIButton!
    
    var viewModel: InformationListGenericViewModel?
    var currentCardID: String?
    var cardFamiliarText: String?
    var cardTitleText: String?
    var cardFileURL: String?
    var cardMessage: String?
    
    // Original values
    private var originalFamiliarValue: String?
    private var originalCardTitle: String?
    private var originaURL: String?
    private var originalMessage: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func deleteAction(_ sender: Any) {
        let alert = UIAlertController(title: NSLocalizedString("memberDetailsAreYouSureToDeleteWarning", comment: ""), message: NSLocalizedString("memberDetailsAreYouSureToDelete", comment: ""), preferredStyle: .alert)
        
        let yesAction = UIAlertAction(title: NSLocalizedString("memberDetailsmemberDetailsAreYouSureToDeleteYes", comment: ""), style: .destructive) { _ in
            self.deleteCard()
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

extension CardDetailsViewController {
    private func setupUI() {
        cardFamiliar.text = cardFamiliarText
        titleTextField.text = cardTitleText
        urlTextField.text = cardFileURL
        messageTextView.text = cardMessage
        
        // Save original values
        originalFamiliarValue = cardFamiliarText
        originalCardTitle = cardTitleText
        originaURL = cardFileURL
        originalMessage = cardMessage
        
        cardDetailsOutlet.text = NSLocalizedString("cardDetailsCardDetailsHeaderTitle", comment: "")
        titleOutlet.text = NSLocalizedString("cardDetailsTitleText", comment: "")
        urlOutlet.text = NSLocalizedString("cardDetailsURL", comment: "")
        messageLabel.text = NSLocalizedString("cardDetailsMessage", comment: "")
        deleteOutlet.setTitle(NSLocalizedString("memberDetailsDelete", comment: ""), for: .normal)
        backOutlet.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
    }
    
    private func hasDataChanged() -> Bool {
        let trimmedOriginalFamiliarValue = originalFamiliarValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedCardFamiliarText = cardFamiliar.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        let trimmedOriginalCardTitle = originalCardTitle?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedTitleText = titleTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        let trimmedOriginalURL = originaURL?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedURLText = urlTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        let trimmedOriginalMessage = originalMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedMessageText = messageTextView.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        return trimmedOriginalFamiliarValue != trimmedCardFamiliarText ||
               trimmedOriginalCardTitle != trimmedTitleText ||
               trimmedOriginalURL != trimmedURLText ||
               trimmedOriginalMessage != trimmedMessageText
    }
    
    private func updateData() {
        let updatecardFamiliar = cardFamiliar.text ?? ""
        let updateCardTitle = titleTextField.text ?? ""
        let updateCardURL = urlTextField.text ?? ""
        let updateCardMessage = messageTextView.text ?? ""
        viewModel?.updateCard(cardID: currentCardID ?? "", cardFamiliar: updatecardFamiliar, cardTitle: updateCardTitle, cardURL: updateCardURL, cardMessage: updateCardMessage, completion: { error in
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
    
    private func deleteCard() {
        showLoader()
        viewModel?.deleteCard(cardID: currentCardID ?? "", completion: { error in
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
