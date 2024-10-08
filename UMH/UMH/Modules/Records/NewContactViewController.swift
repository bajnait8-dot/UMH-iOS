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
    @IBOutlet weak var fullNameTextField: UMHCustomTextField!
    @IBOutlet weak var cellPhoneLabel: UILabel!
    @IBOutlet weak var cellPhoneTextField: UMHCustomTextField!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var emailTextField: UMHCustomTextField!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var addressTextField: UMHCustomTextField!
    @IBOutlet weak var contactTypeLabel: UILabel!
    @IBOutlet weak var contactTypeTextField: UMHCustomTextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var notNowButton: UIButton!
    
    var viewModel: RecordMemberViewmodel?
    
    private let contactTypes = [
        NSLocalizedString("contactType1", comment: ""),
        NSLocalizedString("contactType2", comment: ""),
        NSLocalizedString("contactType4", comment: ""),
        NSLocalizedString("contactType5", comment: ""),
        NSLocalizedString("contactType6", comment: ""),
        NSLocalizedString("contactType7", comment: ""),
        NSLocalizedString("contactType8", comment: "")
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupLoaderView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    @IBAction func continueButtonAction(_ sender: Any) {
        addContactMember()
    }
    
    @IBAction func notNowAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension NewContactViewController {
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        
        emailTextField.configureKeyboard(type: .emailAddress)
        cellPhoneTextField.configureKeyboard(type: .numberPad)
        
        setupTapGesture()
        let relationshipPickerView = UIPickerView()
        relationshipPickerView.delegate = self
        contactTypeTextField.isEnabled = true
        contactTypeTextField.placeholder = NSLocalizedString("selectRelationtTitle", comment: "")
        contactTypeTextField.inputView = relationshipPickerView
        let firstPickerImageView = UIImageView(image: UIImage(named: "pickerImage"))
        firstPickerImageView.contentMode = .center
        firstPickerImageView.frame = CGRect(x: 0, y: 0, width: firstPickerImageView.frame.width + 43, height: firstPickerImageView.frame.height)
        contactTypeTextField.rightView = firstPickerImageView
        contactTypeTextField.rightViewMode = .always
        let relationshipPickerToolbar = UIToolbar()
        relationshipPickerToolbar.sizeToFit()
        let relationshipPickerFlexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let relationshipPickerTitleButton = UIBarButtonItem(title: NSLocalizedString("selectRelationtMessage", comment: ""), style: .plain, target: nil, action: nil)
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
        continueButton.backgroundColor = UIColor(hex: "#E1E8FB")
        continueButton.setTitleColor(UIColor(hex: "#273B80"), for: .normal)
        notNowButton.setTitleColor(UIColor(hex: "#273B80"), for: .normal)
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
    
    private func addContactMember() {
        guard let name = fullNameTextField.text, !name.isEmpty else {
            showEmptyFieldsAlert()
            return
        }
        guard let email = emailTextField.text, !email.isEmpty else {
            showEmptyFieldsAlert()
            return
        }
        guard let phone = cellPhoneTextField.text, !phone.isEmpty else {
            showEmptyFieldsAlert()
            return
        }
        guard let address = addressTextField.text, !address.isEmpty else {
            showEmptyFieldsAlert()
            return
        }
        guard let contactType = contactTypeTextField.text, !contactType.isEmpty else {
            showEmptyFieldsAlert()
            return
        }
        
        showLoader()
        viewModel?.addContact(name: name, email: email, phone: phone, address: address, contactType: contactType, completion: { error in
            DispatchQueue.main.async {
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok") { action in
                        self.hideLoader()
                    }
                } else {
                    self.hideLoader()
                    self.navigationController?.pushViewController(ViewControllerFactory.genericSuccessWhiteModal(type: .importantContactCreated, delegate: self), animated: true)
                }
            }
        })
    }
    
    private func showEmptyFieldsAlert() {
        let alert = UIAlertController(title: NSLocalizedString("importantContactsFillFieldsTitle", comment: ""), message: NSLocalizedString("importantContactsFillFieldsMessage", comment: ""), preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Ok", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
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

extension NewContactViewController: GenericSuccessWhiteModalDelegate {
    func continueButton(_ viewController: GenericSuccessWhiteModalViewController) {
        if let viewControllers = navigationController?.viewControllers {
            for viewController in viewControllers {
                if let viewControllerB = viewController as? InformationListGenericViewController {
                    navigationController?.popToViewController(viewControllerB, animated: true)
                    break
                }
            }
        }
    }
    
    func laterButton(_ viewController: GenericSuccessWhiteModalViewController) {
        // Do nothing
    }
}
