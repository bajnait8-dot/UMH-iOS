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
    @IBOutlet weak var elementTypePicker: UMHCustomTextField!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var titleTextField: UMHCustomTextField!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var descriptionTextField: UMHCustomTextField!
    @IBOutlet weak var linkLabel: UILabel!
    @IBOutlet weak var noteTextView: UITextView!
    @IBOutlet weak var continueOutlet: UIButton!
    @IBOutlet weak var backOutlet: UIButton!
    
    var viewModel: CardsAndNotesViewModel?
    
    private var pickerSelectedURL: String?
    private var pickerView: UIPickerView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupPickerView()
        setupPlaceholders()
        updateContinueButtonState()
        loadCategories()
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
        noteTextView.delegate = self
        noteTextView.layer.cornerRadius = 20
        noteTextView.layer.borderWidth = 2.0
        noteTextView.layer.borderColor = UIColor(fromHex: "#EEEEF2").cgColor
        
        
        titleLabel.text = NSLocalizedString("newFavoriteEnterTitle", comment: "")
        linkLabel.text = NSLocalizedString("newFavoriteLink", comment: "")
        elementTypeLabel.text = NSLocalizedString("newFavoriteFavouriteElementType", comment: "")
        myFavoritesHeaderLabel.text = NSLocalizedString("newFavoriteTitleHeader", comment: "")
        descriptionLabel.text = NSLocalizedString("newFavoriteFavouriteSample", comment: "")
        
        titleTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        descriptionTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        noteTextView.addObserver(self, forKeyPath: "text", options: [.new], context: nil)
    }
    
    private func loadCategories() {
        viewModel?.loadFavoritesCategory { error in
            DispatchQueue.main.async {
                self.pickerView.reloadAllComponents()
            }
        }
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
        elementTypePicker.placeholder = NSLocalizedString("newFavoriteFavouriteElementType", comment: "")
        titleTextField.placeholder = NSLocalizedString("newFavoriteEnterTitle", comment: "")
        descriptionTextField.placeholder = NSLocalizedString("newFavoriteFavouriteSamplePlaceholder", comment: "")
    }
    
    private func saveData() {
        let elemtnType = elementTypePicker.text ?? ""
        let title = titleTextField.text ?? ""
        let description = descriptionTextField.text ?? ""
        let note = noteTextView.text ?? ""
        let url = pickerSelectedURL ?? ""
        showLoader()
        viewModel?.addNewFavorite(favoriteTitle: title, favoriteURL: url, favoriteType: elemtnType, favoriteCategory: description, favoriteNote: note, completion: { error in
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
    
    @objc private func textFieldDidChange(_ textField: UITextField) {
        updateContinueButtonState()
    }
}

extension NewFavoriteSelectionViewController: UIPickerViewDelegate, UIPickerViewDataSource {
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return viewModel?.favoritesCategory.count ?? 0
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return viewModel?.favoritesCategory[row].category
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if let selectedCategory = viewModel?.favoritesCategory[row] {
            elementTypePicker.text = selectedCategory.category
            if let imageUrl = selectedCategory.image {
                pickerSelectedURL = imageUrl
            }
        }
        updateContinueButtonState()
    }
}

extension NewFavoriteSelectionViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        updateContinueButtonState()
    }
}

extension NewFavoriteSelectionViewController {
    private func updateContinueButtonState() {
        let titleNotEmpty = !(titleTextField.text?.isEmpty ?? true)
        let descriptionNotEmpty = !(descriptionTextField.text?.isEmpty ?? true)
        let noteNotEmpty = !(noteTextView.text.isEmpty || noteTextView.text == NSLocalizedString("notePlaceholder", comment: ""))
        
        continueOutlet.isEnabled = titleNotEmpty && descriptionNotEmpty && noteNotEmpty
    }
    
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if keyPath == "text", let textView = object as? UITextView {
            if textView == noteTextView {
                updateContinueButtonState()
            }
        }
    }
}

extension NewFavoriteSelectionViewController: UITextFieldDelegate {
    func textFieldDidEndEditing(_ textField: UITextField) {
        updateContinueButtonState()
    }
}
