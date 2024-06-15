//
//  RecordMemberViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 25/01/24.
//

import UIKit

class RecordMemberViewController: UIViewController {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var enterMailLabel: UILabel!
    @IBOutlet weak var mailtextField: UITextField!
    @IBOutlet weak var cellPhoneLabel: UILabel!
    @IBOutlet weak var cellPhoneTextField: UITextField!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var nameTextField: UITextField!
    @IBOutlet weak var relationshipLabel: UILabel!
    @IBOutlet weak var relationshipTextField: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var notNowButton: UIButton!
    
    var viewModel: RecordMemberViewmodel?
    private var loaderView: UIView!
    
    private let relationshipTags = [
        NSLocalizedString("relationship1", comment: ""),
        NSLocalizedString("relationship2", comment: ""),
        NSLocalizedString("relationship3", comment: ""),
        NSLocalizedString("relationship4", comment: ""),
        NSLocalizedString("relationship5", comment: ""),
        NSLocalizedString("relationship6", comment: ""),
        NSLocalizedString("relationship7", comment: ""),
        NSLocalizedString("relationship8", comment: ""),
        NSLocalizedString("relationship9", comment: ""),
        NSLocalizedString("relationship10", comment: ""),
        NSLocalizedString("relationship11", comment: ""),
        NSLocalizedString("relationship12", comment: ""),
        NSLocalizedString("relationship13", comment: ""),
        NSLocalizedString("relationship14", comment: ""),
        NSLocalizedString("relationship15", comment: ""),
        NSLocalizedString("relationship16", comment: ""),
        NSLocalizedString("relationship17", comment: ""),
        NSLocalizedString("relationship18", comment: ""),
        NSLocalizedString("relationship19", comment: ""),
        NSLocalizedString("relationship20", comment: ""),
        NSLocalizedString("relationship21", comment: ""),
        NSLocalizedString("relationship22", comment: ""),
        NSLocalizedString("relationship23", comment: ""),
        NSLocalizedString("relationship24", comment: ""),
        NSLocalizedString("relationship25", comment: ""),
        NSLocalizedString("relationship26", comment: ""),
        NSLocalizedString("relationship27", comment: ""),
        NSLocalizedString("relationship28", comment: ""),
        NSLocalizedString("relationship29", comment: "")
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
        addFamilyMember()
    }
    
    @IBAction func notNowAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension RecordMemberViewController {
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        setupTapGesture()
        let relationshipPickerView = UIPickerView()
        relationshipPickerView.delegate = self
        relationshipTextField.isEnabled = true
        relationshipTextField.placeholder = "Seleccione una relación"
        relationshipTextField.inputView = relationshipPickerView
        let firstPickerImageView = UIImageView(image: UIImage(named: "pickerImage"))
        firstPickerImageView.contentMode = .center
        firstPickerImageView.frame = CGRect(x: 0, y: 0, width: firstPickerImageView.frame.width + 43, height: firstPickerImageView.frame.height)
        relationshipTextField.rightView = firstPickerImageView
        relationshipTextField.rightViewMode = .always
        let relationshipPickerToolbar = UIToolbar()
        relationshipPickerToolbar.sizeToFit()
        let relationshipPickerFlexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let relationshipPickerTitleButton = UIBarButtonItem(title: "Seleccione una relación", style: .plain, target: nil, action: nil)
        let relationshipPickerDoneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(doneButtonPressed))
        relationshipPickerToolbar.setItems([relationshipPickerFlexibleSpace, relationshipPickerTitleButton, relationshipPickerFlexibleSpace, relationshipPickerDoneButton], animated: true)
        relationshipTextField.inputAccessoryView = relationshipPickerToolbar
        continueButton.layer.cornerRadius = 20
        notNowButton.layer.cornerRadius = 20
        
        titleLabel.text = NSLocalizedString("recordMemberTitle", comment: "")
        enterMailLabel.text = NSLocalizedString("recordMemberEnterMail", comment: "")
        mailtextField.placeholder = NSLocalizedString("recordMemberEntermailPlaceHolder", comment: "")
        cellPhoneLabel.text = NSLocalizedString("recordMemberEnterPhone", comment: "")
        cellPhoneTextField.placeholder = NSLocalizedString("recordMemberEnterPhonePlaceholder", comment: "")
        nameLabel.text = NSLocalizedString("recordMemberName", comment: "")
        nameTextField.placeholder = NSLocalizedString("recordMemberNamePlaceholder", comment: "")
        relationshipLabel.text = NSLocalizedString("recordMemberRelationship", comment: "")
        relationshipTextField.placeholder = NSLocalizedString("recordMemberRelationshipPlaceholder", comment: "")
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
        relationshipTextField.resignFirstResponder()
    }
    
    @objc func doneButtonPressed() {
        relationshipTextField.resignFirstResponder()
        relationshipTextField.resignFirstResponder()
    }
    
    private func addFamilyMember() {
        guard let email = mailtextField.text else { return }
        guard let name = nameTextField.text else { return }
        guard let phone = cellPhoneTextField.text else { return }
        guard let relationShip = relationshipTextField.text else { return }
        showLoader()
        viewModel?.addFamilyMember(email: email, name: name, phone: phone, relationship: relationShip, completion: { error in
            DispatchQueue.main.async {
                if let error = error {
                    self.showSimpleErrorAlert(message: error.localizedDescription) { action in
                        self.dismiss(animated: true)
                    }
                } else {
                    self.hideLoader()
                    self.showSimpleErrorAlert(message: NSLocalizedString("familiarAddedSucces", comment: "")) { action in
                        self.navigationController?.popViewController(animated: true)
                    }
                }
            }
        })
    }
}

extension RecordMemberViewController {
    private func setupLoaderView() {
        loaderView = UIView(frame: UIScreen.main.bounds)
        loaderView.backgroundColor = UIColor.white.withAlphaComponent(1.0)
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.center = loaderView.center
        activityIndicator.startAnimating()
        loaderView.addSubview(activityIndicator)
        UIApplication.shared.keyWindowInConnectedScenes?.addSubview(loaderView)
        loaderView.isHidden = true
    }
    
    private func showLoader() {
        loaderView.isHidden = false
    }
    
    private func hideLoader() {
        loaderView.isHidden = true
    }
}

extension RecordMemberViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return pickerView == relationshipTextField.inputView ? relationshipTags.count : 0
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return pickerView == relationshipTextField.inputView ? relationshipTags[row] : nil
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == relationshipTextField.inputView {
            relationshipTextField.text = relationshipTags[row]
        }
    }
}
