//
//  MemberDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 17/06/24.
//

import UIKit

class MemberDetailsViewController: UIViewController {
    
    @IBOutlet weak var relationship: UILabel!
    @IBOutlet weak var contactInformation: UILabel!
    @IBOutlet weak var nameStack: UIStackView!
    @IBOutlet weak var name: UILabel!
    @IBOutlet weak var nameTextField: UMHCustomTextField!
    @IBOutlet weak var phoneStack: UIStackView!
    @IBOutlet weak var phone: UILabel!
    @IBOutlet weak var phoneTextField: UMHCustomTextField!
    @IBOutlet weak var mailStack: UIStackView!
    @IBOutlet weak var mail: UILabel!
    @IBOutlet weak var mailtextField: UMHCustomTextField!
    @IBOutlet weak var addressStack: UIStackView!
    @IBOutlet weak var directionLabel: UILabel!
    @IBOutlet weak var directionTextField: UMHCustomTextField!
    @IBOutlet weak var buttonsStack: UIStackView!
    @IBOutlet weak var deleteOutlet: UIButton!
    @IBOutlet weak var backOutlet: UIButton!
    
    var viewModel: InformationListGenericViewModel?
    var memberFullName: String?
    var memberPhone: String?
    var memberMail: String?
    var memberRelationship: String?
    var currentMemberID: String?
    var contactAddress: String?
    
    var flowType: InformationListGenericType = .familiarInformation
    
    // Configurationvalues
    var hideAddressStack: Bool = false
    
    // Original values
    private var originalFullName: String?
    private var originalPhone: String?
    private var originalMail: String?
    private var originalRelationship: String?
    private var originalAddressValue: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func deleteAction(_ sender: Any) {
        let alert = UIAlertController(title: NSLocalizedString("memberDetailsAreYouSureToDeleteWarning", comment: ""), message: NSLocalizedString("memberDetailsAreYouSureToDelete", comment: ""), preferredStyle: .alert)
        
        let yesAction = UIAlertAction(title: NSLocalizedString("memberDetailsmemberDetailsAreYouSureToDeleteYes", comment: ""), style: .destructive) { _ in
            self.deleteMember()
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

extension MemberDetailsViewController {
    private func setupUI() {
        phoneTextField.configureKeyboard(type: .phonePad)
        mailtextField.configureKeyboard(type: .emailAddress)
        contactInformation.text = NSLocalizedString("memberDetailsContactInformation", comment: "")
        name.text = NSLocalizedString("memberDetailsName", comment: "")
        phone.text = NSLocalizedString("memberDetailsPhone", comment: "")
        mail.text = NSLocalizedString("memberDetailsEmail", comment: "")
        deleteOutlet.setTitle(NSLocalizedString("memberDetailsDelete", comment: ""), for: .normal)
        backOutlet.setTitle(NSLocalizedString("memberDetailsBack", comment: ""), for: .normal)
        
        relationship.text = memberRelationship
        nameTextField.text = memberFullName
        phoneTextField.text = memberPhone
        mailtextField.text = memberMail
        directionTextField.text = contactAddress
        
        // Save original values
        originalFullName = memberFullName
        originalPhone = memberPhone
        originalMail = memberMail
        originalRelationship = memberRelationship
        originalAddressValue = contactAddress
        
        if hideAddressStack {
            addressStack.isHidden = true
        }
    }
    
    private func hasDataChanged() -> Bool {
        let trimmedOriginalFullName = originalFullName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedNameText = nameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        let trimmedOriginalPhone = originalPhone?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedPhoneText = phoneTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        let trimmedOriginalMail = originalMail?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedMailText = mailtextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        let trimmedOriginalRelationship = originalRelationship?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedRelationshipText = relationship.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        let trimmedOriginalAddress = originalAddressValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedAddressText = directionTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        return trimmedOriginalFullName != trimmedNameText ||
               trimmedOriginalPhone != trimmedPhoneText ||
               trimmedOriginalMail != trimmedMailText ||
               trimmedOriginalRelationship != trimmedRelationshipText ||
               trimmedOriginalAddress != trimmedAddressText
    }
    
    private func updateData() {
        showLoader()
        switch flowType {
        case .distributions:
            break
        case .favorites:
            break
        case .newGift:
            break
        case .notesAndMoreStuff:
            break
        case .familiarInformation:
            updateFamiliarInformation()
        case .importantContacts:
            updateContactInformation()
        case .cardsList:
            break
        case .newTask:
            break
        }
    }
    
    private func updateFamiliarInformation() {
        let updatedFullName = nameTextField.text ?? ""
        let updatedPhone = phoneTextField.text ?? ""
        let updatedMail = mailtextField.text ?? ""
        let updatedRelationship = relationship.text ?? ""
        viewModel?.updateFamiliar(memberID: currentMemberID ?? "", fullName: updatedFullName, phone: updatedPhone, mail: updatedMail, relationship: updatedRelationship) { error in
            DispatchQueue.main.async {
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        }
    }
    
    private func updateContactInformation() {
        let updatedFullName = nameTextField.text ?? ""
        let updatedPhone = phoneTextField.text ?? ""
        let updatedMail = mailtextField.text ?? ""
        let updatedRelationship = relationship.text ?? ""
        let updateAddress = directionTextField.text ?? ""
        viewModel?.updateContact(contactID: currentMemberID ?? "", fullName: updatedFullName, phone: updatedPhone, mail: updatedMail, relationship: updatedRelationship, address: updateAddress, completion: { error in
            DispatchQueue.main.async {
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        })
    }
    
    private func deleteMember() {
        showLoader()
        switch flowType {
        case .distributions:
            break
            
        case .favorites:
            break
        case .newGift:
            break
        case .notesAndMoreStuff:
            break
        case .familiarInformation:
            deleteFamiliarMember()
        case .importantContacts:
            deleteContact()
        case .cardsList:
            deleteCard()
        case .newTask:
            break
        }
    }
    
    private func deleteFamiliarMember() {
        viewModel?.deleteFamiliar(memberID: currentMemberID ?? "", completion: { error in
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
    
    private func deleteContact() {
        viewModel?.deleteContact(contactID: currentMemberID ?? "", completion: { error in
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
    
    private func deleteCard() {
        
    }
}
