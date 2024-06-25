//
//  MyFavouritesSelectionViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 27/01/24.
//

import UIKit

class NewFavoriteSelectionViewController: UIViewController {
    
    @IBOutlet weak var myFavoritesHeaderLabel: UILabel!
    @IBOutlet weak var elementTypeLabel: UILabel!
    @IBOutlet weak var elementTypePicker: UITextField!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var titleTextField: UITextField!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var descriptionTextField: UITextField!
    @IBOutlet weak var linkLabel: UILabel!
    @IBOutlet weak var linkTextField: UITextField!
    @IBOutlet weak var continueOutlet: UIButton!
    @IBOutlet weak var backOutlet: UIButton!
    
    var viewModel: CardsAndNotesViewModel?
    
    private let favoritesCategory = [
        NSLocalizedString("favoriteCategory1", comment: ""),
        NSLocalizedString("favoriteCategory2", comment: ""),
        NSLocalizedString("favoriteCategory3", comment: ""),
        NSLocalizedString("favoriteCategory4", comment: ""),
        NSLocalizedString("favoriteCategory5", comment: "")
    ]
    
    private var pickerView: UIPickerView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupPickerView()
        setupPlaceholders()
    }
    
    @IBAction func continueAction(_ sender: Any) {
        saveData()
    }
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}

extension NewFavoriteSelectionViewController {
    private func setupUI() {
        continueOutlet.layer.cornerRadius = 20.0
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
    }
    
    private func setupPickerView() {
        pickerView = UIPickerView()
        pickerView.delegate = self
        pickerView.dataSource = self
        elementTypePicker.inputView = pickerView
        elementTypePicker.delegate = self
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(donePicker))
        toolbar.setItems([doneButton], animated: false)
        toolbar.isUserInteractionEnabled = true
        elementTypePicker.inputAccessoryView = toolbar
    }
    
    @objc private func donePicker() {
        elementTypePicker.resignFirstResponder()
    }
    
    private func setupPlaceholders() {
        elementTypePicker.placeholder = NSLocalizedString("Select Category", comment: "")
        titleTextField.placeholder = NSLocalizedString("Enter title", comment: "")
        descriptionTextField.placeholder = NSLocalizedString("Enter description", comment: "")
        linkTextField.placeholder = NSLocalizedString("Enter link", comment: "")
    }
    
    private func saveData() {
        let elemtnType = elementTypePicker.text ?? ""
        let title = titleTextField.text ?? ""
        let description = descriptionTextField.text ?? ""
        let url = linkTextField.text ?? ""
        showLoader()
        viewModel?.addNewFavorite(favoriteTitle: title, favoriteType: elemtnType, favoriteCategory: description, favoriteLink: url, completion: { error in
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

extension NewFavoriteSelectionViewController: UIPickerViewDelegate, UIPickerViewDataSource {
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return favoritesCategory.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return favoritesCategory[row]
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        elementTypePicker.text = favoritesCategory[row]
    }
}

extension NewFavoriteSelectionViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return false
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == elementTypePicker {
            
        }
        return true
    }
}
