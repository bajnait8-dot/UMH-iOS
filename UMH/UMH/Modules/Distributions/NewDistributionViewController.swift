//
//  NewDistributionViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 27/01/24.
//

import UIKit

class NewDistributionViewController: UIViewController {
    
    @IBOutlet weak var titleHeader: UILabel!
    @IBOutlet weak var firstStack: UIStackView!
    @IBOutlet weak var firstLabel: UILabel!
    @IBOutlet weak var firstTextField: UMHCustomTextField!
    @IBOutlet weak var secondStack: UIStackView!
    @IBOutlet weak var secondLabel: UILabel!
    @IBOutlet weak var secondTextField: UMHCustomTextField!
    @IBOutlet weak var thirdStack: UIStackView!
    @IBOutlet weak var thirdLabel: UILabel!
    @IBOutlet weak var thirdTextfield: UMHCustomTextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    
    var viewModel: CardsAndNotesViewModel?
    private var destinationsNames = [String]()
    
    // Selection
    private var familyMemberSected: String?
    private var familyMemberRelationShip: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchFamilyMembers()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        registerDistribution()
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension NewDistributionViewController {
    private func setupUI() {
        secondTextField.configureKeyboard(type: .numberPad)
        let firstPickerView = UIPickerView()
        firstPickerView.delegate = self
        firstPickerView.dataSource = self
        firstTextField.isEnabled = true
        firstTextField.placeholder = NSLocalizedString("newCardPickerSelectorDestination", comment: "")
        firstTextField.inputView = firstPickerView
        firstTextField.inputAccessoryView = createPickerToolbar(selector: #selector(doneButtonPressed))
        
        continueButton.layer.cornerRadius = 20
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
    }
    
    private func registerDistribution() {
        showLoader()
        guard let distributionMember = familyMemberSected else { return }
        guard let distributionRelation = familyMemberRelationShip else { return }
        let ammount = secondTextField.text
        let reason = thirdTextfield.text
        viewModel?.registerDistributon(distributionTo: distributionMember, distributionAmmount: ammount ?? "", distributionReason: reason ?? "", distributionRelationShip: distributionRelation, completion: { error in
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
    
    @objc func doneButtonPressed() {
        firstTextField.resignFirstResponder()
    }
    
    private func createPickerToolbar(selector: Selector) -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let titleButton = UIBarButtonItem(title: NSLocalizedString("newCardPickerSelectorSelectAndOption", comment: ""), style: .plain, target: nil, action: nil)
        let doneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: selector)
        toolbar.setItems([flexibleSpace, titleButton, flexibleSpace, doneButton], animated: true)
        return toolbar
    }
    
    private func updateDestinationsNamesPicker() {
        if let familyMembersNames = viewModel?.familyMembersNames {
            destinationsNames = familyMembersNames.isEmpty ? [NSLocalizedString("otherFamilyMember", comment: "")] : [""] + familyMembersNames
            DispatchQueue.main.async {
                self.firstTextField.reloadInputViews()
            }
        }
    }
    
    private func fetchFamilyMembers() {
        viewModel?.getFamiliarInformation { [weak self] error in
            if let error = error {
                print("Error fetching family members: \(error)")
            } else {
                self?.updateDestinationsNamesPicker()
            }
        }
    }
}

extension NewDistributionViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView == firstTextField.inputView {
            return destinationsNames.count
        }
        return 0
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView == firstTextField.inputView {
            return destinationsNames[row]
        }
        return nil
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == firstTextField.inputView {
            if row < destinationsNames.count {
                let selectedMember = destinationsNames[row]
                firstTextField.text = selectedMember
                if let familyMembers = viewModel?.familyMembers {
                    for member in familyMembers {
                        if member.name == selectedMember {
                            familyMemberSected = member.name
                            familyMemberRelationShip = member.relationship
                            break
                        }
                    }
                }
            } else {
                print("Error: Index out of range for destinationsNames")
            }
        }
    }
}
