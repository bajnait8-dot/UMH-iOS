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
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var phoneStack: UIStackView!
    @IBOutlet weak var phone: UILabel!
    @IBOutlet weak var phoneTextField: UITextField!
    @IBOutlet weak var mailStack: UIStackView!
    @IBOutlet weak var mail: UILabel!
    @IBOutlet weak var mailtextField: UITextField!
    @IBOutlet weak var buttonsStack: UIStackView!
    @IBOutlet weak var deleteOutlet: UIButton!
    @IBOutlet weak var backOutlet: UIButton!
    
    var viewModel: InformationListGenericViewModel?
    var memberFullName: String?
    var memberPhone: String?
    var memberMail: String?
    var memberRelationship: String?
    var currentMemberID: String?
    
    // Original values
    private var originalFullName: String?
    private var originalPhone: String?
    private var originalMail: String?
    private var originalRelationship: String?
    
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
            updateData()
        }
        self.navigationController?.popViewController(animated: true)
    }
}

extension MemberDetailsViewController {
    private func setupUI() {
        contactInformation.text = NSLocalizedString("memberDetailsContactInformation", comment: "")
        name.text = NSLocalizedString("memberDetailsName", comment: "")
        phone.text = NSLocalizedString("memberDetailsPhone", comment: "")
        mail.text = NSLocalizedString("memberDetailsEmail", comment: "")
        deleteOutlet.setTitle(NSLocalizedString("memberDetailsDelete", comment: ""), for: .normal)
        backOutlet.setTitle(NSLocalizedString("memberDetailsBack", comment: ""), for: .normal)
        relationship.text = memberRelationship?.capitalized
        nameTextField.text = memberFullName?.capitalized
        phoneTextField.text = memberPhone
        mailtextField.text = memberMail
        
        // Guardar valores originales
        originalFullName = memberFullName?.capitalized
        originalPhone = memberPhone
        originalMail = memberMail
        originalRelationship = memberRelationship?.capitalized
    }
    
    private func hasDataChanged() -> Bool {
        return originalFullName != nameTextField.text ||
               originalPhone != phoneTextField.text ||
               originalMail != mailtextField.text ||
               originalRelationship != relationship.text
    }
    
    private func updateData() {
        showLoader()
        let updatedFullName = nameTextField.text ?? ""
        let updatedPhone = phoneTextField.text ?? ""
        let updatedMail = mailtextField.text ?? ""
        let updatedRelationship = relationship.text ?? ""
        self.showLoader()
        viewModel?.updateFamiliar(memberID: currentMemberID ?? "", fullName: updatedFullName, phone: updatedPhone, mail: updatedMail, relationship: updatedRelationship) { error in
            DispatchQueue.main.async {
                self.hideLoader()
                if error != nil {
                    self.hideLoader()
                } else {
                    self.hideLoader()
                    self.navigationController?.popViewController(animated: true)
                }
            }
        }
    }
    
    private func deleteMember() {
        showLoader()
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
}

