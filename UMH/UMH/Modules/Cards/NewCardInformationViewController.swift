//
//  NewCardInformationViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 19/01/24.
//

import UIKit
import CoreData

class NewCardInformationViewController: UIViewController {

    @IBOutlet weak var newCardHeader: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var titleTextField: UMHCustomTextField!
    @IBOutlet weak var destinationLabel: UILabel!
    @IBOutlet weak var cardFirstPicker: UMHCustomTextField!
    @IBOutlet weak var cardType: UILabel!
    @IBOutlet weak var cardTypeTextField: UITextField!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var laterButton: UIButton!
    
    private var destinationsNames = [String]()
    private var cardsTypesOptions = [
        NSLocalizedString("cardType1", comment: ""),
        NSLocalizedString("cardType2", comment: ""),
        NSLocalizedString("cardType3", comment: "")
    ]
    
    var viewModel: CardsAndNotesViewModel?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchFamilyMembers()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        guard let cardTitle = titleTextField.text, !cardTitle.isEmpty,
              let cardDestination = cardFirstPicker.text,
              let cardType = cardTypeTextField.text else {
            return
        }
        saveCard(title: cardTitle, destination: cardDestination, type: cardType)
        self.navigationController?.pushViewController(ViewControllerFactory.newCardSecondStep(cardTitle: cardTitle, cardDestinationName: cardDestination), animated: true)
    }
    
    @IBAction func afterAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension NewCardInformationViewController {
    private func setupUI() {
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
        
        let firstPickerView = UIPickerView()
        firstPickerView.delegate = self
        firstPickerView.dataSource = self
        cardFirstPicker.isEnabled = true
        cardFirstPicker.placeholder = NSLocalizedString("newCardPickerSelectorDestination", comment: "")
        cardFirstPicker.inputView = firstPickerView
        cardFirstPicker.inputAccessoryView = createPickerToolbar(selector: #selector(doneButtonPressed))
        
        let secondPickerView = UIPickerView()
        secondPickerView.delegate = self
        secondPickerView.dataSource = self
        cardTypeTextField.isEnabled = true
        cardTypeTextField.placeholder = NSLocalizedString("newCardPickerSelectorOtherOption", comment: "")
        cardTypeTextField.inputView = secondPickerView
        cardTypeTextField.inputAccessoryView = createPickerToolbar(selector: #selector(doneButtonPressed))
        
        setupRightView(for: cardFirstPicker, with: "pickerImage")
        setupRightView(for: cardTypeTextField, with: "pickerImage")
        
        continueButton.layer.cornerRadius = 20
        continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
        continueButton.backgroundColor = UIColor(hex: "#E1E8FB")
        continueButton.setTitleColor(UIColor(hex: "#273B80"), for: .normal)
        
        laterButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
        laterButton.setTitleColor(UIColor(hex: "#273B80"), for: .normal)
        
        newCardHeader.text = NSLocalizedString("yourCardsNewCard", comment: "")
        titleLabel.text = NSLocalizedString("yourCardsEnterTitle", comment: "")
        destinationLabel.text = NSLocalizedString("yourCardsSelectDestination", comment: "")
        cardType.text = NSLocalizedString("yourCardsCardType", comment: "")
        titleTextField.placeholder = NSLocalizedString("yourCardsTitle", comment: "")
        cardFirstPicker.placeholder = NSLocalizedString("yourCardsDestination", comment: "")
        cardTypeTextField.placeholder = NSLocalizedString("yourCardsCreateCardUploadDocument", comment: "")
        
        setupTapGesture()
    }
    
    private func saveCard(title: String, destination: String, type: String) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let uid = viewModel?.firebaseManager.auth.currentUser?.uid
        let context = appDelegate.persistentContainer.viewContext
        let newCard = OfflineLetter(context: context)
        newCard.title = title
        newCard.destination = destination
        newCard.type = type
        newCard.uid = uid
        
        do {
            try context.save()
            print("Card saved successfully")
        } catch {
            print("Failed to save card: \(error)")
        }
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
    
    private func setupRightView(for textField: UITextField, with imageName: String) {
        let imageView = UIImageView(image: UIImage(named: imageName))
        imageView.contentMode = .center
        imageView.frame = CGRect(x: 0, y: 0, width: imageView.frame.width + 43, height: imageView.frame.height)
        textField.rightView = imageView
        textField.rightViewMode = .always
    }
    
    private func updateDestinationsNamesPicker() {
        if let familyMembersNames = viewModel?.familyMembersNames {
            destinationsNames = familyMembersNames.isEmpty ? [NSLocalizedString("otherFamilyMember", comment: "")] : [""] + familyMembersNames
            DispatchQueue.main.async {
                self.cardFirstPicker.reloadInputViews()
            }
        }
    }
    
    private func setupTapGesture() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc private func handleTap() {
        cardFirstPicker.resignFirstResponder()
        cardTypeTextField.resignFirstResponder()
    }

    @objc func doneButtonPressed() {
        cardFirstPicker.resignFirstResponder()
        cardTypeTextField.resignFirstResponder()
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

extension NewCardInformationViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView == cardFirstPicker.inputView {
            return destinationsNames.count
        } else if pickerView == cardTypeTextField.inputView {
            return cardsTypesOptions.count
        }
        return 0
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView == cardFirstPicker.inputView {
            return destinationsNames[row]
        } else if pickerView == cardTypeTextField.inputView {
            return cardsTypesOptions[row]
        }
        return nil
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == cardFirstPicker.inputView {
            if row < destinationsNames.count {
                cardFirstPicker.text = destinationsNames[row]
            } else {
                print("Error: Index out of range for destinationsNames")
            }
        } else if pickerView == cardTypeTextField.inputView {
            if row < cardsTypesOptions.count {
                cardTypeTextField.text = cardsTypesOptions[row]
            } else {
                print("Error: Index out of range for cardsTypesOptions")
            }
        }
    }
}
