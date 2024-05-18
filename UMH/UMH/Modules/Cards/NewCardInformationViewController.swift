//
//  NewCardInformationViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 19/01/24.
//

import UIKit

class NewCardInformationViewController: UIViewController {

    @IBOutlet weak var newCardHeader: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var titleTextField: UITextField!
    @IBOutlet weak var destinationLabel: UILabel!
    @IBOutlet weak var cardFirstPicker: UITextField!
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
    
    var model: CardsAndNotesViewModel?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        model?.fetchCardsDestinationsNames(completion: { [weak self] in
            self?.updateDestinationsNamesPicker()
        })
    }
    
    @IBAction func continueAction(_ sender: Any) {
        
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
        cardFirstPicker.isEnabled = true
        cardFirstPicker.placeholder = NSLocalizedString("newCardPickerSelectorDestination", comment: "")
        cardFirstPicker.inputView = firstPickerView
        let firstPickerToolbar = UIToolbar()
        firstPickerToolbar.sizeToFit()
        let firstPickerFlexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let firstPickerTitleButton = UIBarButtonItem(title: NSLocalizedString("newCardPickerSelectorSelectAndOption", comment: ""), style: .plain, target: nil, action: nil)
        let firstPickerDoneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(doneButtonPressed))
        firstPickerToolbar.setItems([firstPickerFlexibleSpace, firstPickerTitleButton, firstPickerFlexibleSpace, firstPickerDoneButton], animated: true)
        cardFirstPicker.inputAccessoryView = firstPickerToolbar
        
        let secondPickerView = UIPickerView()
        secondPickerView.delegate = self
        cardTypeTextField.isEnabled = true
        cardTypeTextField.placeholder = NSLocalizedString("newCardPickerSelectorOtherOption", comment: "")
        cardTypeTextField.inputView = secondPickerView
        let secondPickerToolbar = UIToolbar()
        secondPickerToolbar.sizeToFit()
        let secondPickerFlexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let secondPickerTitleButton = UIBarButtonItem(title: NSLocalizedString("newCardPickerSelectorSelectAndOption", comment: ""), style: .plain, target: nil, action: nil)
        let secondPickerDoneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(doneButtonPressed))
        secondPickerToolbar.setItems([secondPickerFlexibleSpace, secondPickerTitleButton, secondPickerFlexibleSpace, secondPickerDoneButton], animated: true)
        cardTypeTextField.inputAccessoryView = secondPickerToolbar
        
        let firstPickerImageView = UIImageView(image: UIImage(named: "pickerImage"))
        firstPickerImageView.contentMode = .center
        firstPickerImageView.frame = CGRect(x: 0, y: 0, width: firstPickerImageView.frame.width + 43, height: firstPickerImageView.frame.height)
        cardFirstPicker.rightView = firstPickerImageView
        cardFirstPicker.rightViewMode = .always
        
        let secondPickerImageView = UIImageView(image: UIImage(named: "pickerImage"))
        secondPickerImageView.contentMode = .center
        secondPickerImageView.frame = CGRect(x: 0, y: 0, width: secondPickerImageView.frame.width + 43, height: secondPickerImageView.frame.height)
        cardTypeTextField.rightView = secondPickerImageView
        cardTypeTextField.rightViewMode = .always
        
        continueButton.layer.cornerRadius = 20
        continueButton.setTitle(NSLocalizedString("continueButton", comment: ""), for: .normal)
        laterButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
        setupTapGesture()
        newCardHeader.text = NSLocalizedString("yourCardsNewCard", comment: "")
        titleLabel.text = NSLocalizedString("yourCardsEnterTitle", comment: "")
        destinationLabel.text = NSLocalizedString("yourCardsSelectDestination", comment: "")
        cardType.text = NSLocalizedString("yourCardsCardType", comment: "")
        laterButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
        titleTextField.placeholder = NSLocalizedString("yourCardsTitle", comment: "")
        cardFirstPicker.placeholder = NSLocalizedString("yourCardsDestination", comment: "")
        cardTypeTextField.placeholder = NSLocalizedString("yourCardsCreateCardUploadDocument", comment: "")
    }
    
    private func updateDestinationsNamesPicker() {
        if let destinationsModel = model?.destinationsModel {
            destinationsNames = [""] + (destinationsModel.destinationsNames ?? [])
            DispatchQueue.main.async {
                self.cardFirstPicker.reloadInputViews()
            }
        }
    }
    
    private func updateCardsTypesPicker() {
        if let cardsTypesModel = model?.cardsTypesModel {
            cardsTypesOptions = [""] + (cardsTypesModel.cardsTypesLists ?? [])
            DispatchQueue.main.async {
                self.cardTypeTextField.reloadInputViews()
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
}

extension NewCardInformationViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return pickerView == cardFirstPicker.inputView ? destinationsNames.count : cardsTypesOptions.count
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return pickerView == cardFirstPicker.inputView ? destinationsNames[row] : cardsTypesOptions[row]
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == cardFirstPicker.inputView {
            cardFirstPicker.text = destinationsNames[row]
        } else if pickerView == cardTypeTextField.inputView {
            cardTypeTextField.text = cardsTypesOptions[row]
        }
    }
}
