//
//  NewContactViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 26/01/24.
//

import UIKit

class NewContactViewController: UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var fullNameTextField: UITextField!
    @IBOutlet weak var cellPhoneLabel: UILabel!
    @IBOutlet weak var cellPhoneTextField: UITextField!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var emailTextField: UITextField!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var addressTextField: UITextField!
    @IBOutlet weak var contactTypeLabel: UILabel!
    @IBOutlet weak var contactTypeTextField: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var notNowButton: UIButton!
    
    private let contactTypes = [
        "Familiar", "Negocio",
        "Abogado", "Dr."
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        
    }
    
    @IBAction func notNowAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension NewContactViewController {
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        setupTapGesture()
        let relationshipPickerView = UIPickerView()
        relationshipPickerView.delegate = self
        contactTypeTextField.isEnabled = true
        contactTypeTextField.placeholder = "Seleccione una relación"
        contactTypeTextField.inputView = relationshipPickerView
        let firstPickerImageView = UIImageView(image: UIImage(named: "pickerImage"))
        firstPickerImageView.contentMode = .center
        firstPickerImageView.frame = CGRect(x: 0, y: 0, width: firstPickerImageView.frame.width + 43, height: firstPickerImageView.frame.height)
        contactTypeTextField.rightView = firstPickerImageView
        contactTypeTextField.rightViewMode = .always
        let relationshipPickerToolbar = UIToolbar()
        relationshipPickerToolbar.sizeToFit()
        let relationshipPickerFlexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let relationshipPickerTitleButton = UIBarButtonItem(title: "Seleccione el típo de contácto", style: .plain, target: nil, action: nil)
        let relationshipPickerDoneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(doneButtonPressed))
        relationshipPickerToolbar.setItems([relationshipPickerFlexibleSpace, relationshipPickerTitleButton, relationshipPickerFlexibleSpace, relationshipPickerDoneButton], animated: true)
        contactTypeTextField.inputAccessoryView = relationshipPickerToolbar
        continueButton.layer.cornerRadius = 20
        notNowButton.layer.cornerRadius = 20
        
        titleLabel.text = NSLocalizedString("yourRegisteredContactsNewContactTitle", comment: "")
        nameLabel.text = NSLocalizedString("yourRegisteredContactsEnterName", comment: "")
        fullNameTextField.placeholder = NSLocalizedString("yourRegisteredContactsEnterNamePlaceholder", comment: "")
        cellPhoneLabel.text = NSLocalizedString("yourRegisteredContactsPhone", comment: "")
        cellPhoneTextField.placeholder = NSLocalizedString("yourRegisteredContactsPhonePlaceholder", comment: "")
        emailTextField.placeholder = NSLocalizedString("yourRegisteredContactsEmail", comment: "")
        emailTextField.placeholder = NSLocalizedString("yourRegisteredContactsEmailPlaceholder", comment: "")
        addressLabel.text = NSLocalizedString("yourRegisteredContactsAddress", comment: "")
        addressTextField.placeholder = NSLocalizedString("yourRegisteredContactsAddressPlaceholder", comment: "")
        contactTypeLabel.text = NSLocalizedString("yourRegisteredContactsContactType", comment: "")
        contactTypeTextField.placeholder = NSLocalizedString("yourRegisteredContactsContactTypePlaceholder", comment: "")
        contactTypeTextField.placeholder = NSLocalizedString("recordMemberRelationshipPlaceholder", comment: "")
        continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
        notNowButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
    }
    
    private func setupTapGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc private func handleTap() {
        contactTypeTextField.resignFirstResponder()
    }
    
    @objc func doneButtonPressed() {
        contactTypeTextField.resignFirstResponder()
        contactTypeTextField.resignFirstResponder()
    }
}

extension NewContactViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return pickerView == contactTypeTextField.inputView ? contactTypes.count : 0
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return pickerView == contactTypeTextField.inputView ? contactTypes[row] : nil
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == contactTypeTextField.inputView {
            contactTypeTextField.text = contactTypes[row]
        }
    }
}
