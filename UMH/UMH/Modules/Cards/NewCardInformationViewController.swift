//
//  NewCardInformationViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 19/01/24.
//

import UIKit

class NewCardInformationViewController: UIViewController {

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var titleTextField: UITextField!
    @IBOutlet weak var destinationLabel: UILabel!
    @IBOutlet weak var pickerTextField: UITextField!
    
    private let salutations = ["", "Option 1.", "Option 2.", "Option 3."]

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
}

extension NewCardInformationViewController {
    private func setupUI() {
        
        let pickerView = UIPickerView()
        pickerView.delegate = self
        pickerTextField.isEnabled = true
        pickerTextField.placeholder = "Destinatario"
        pickerTextField.inputView = pickerView
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let flexibleSpaceLeft = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let titleButton = UIBarButtonItem(title: "Seleccione una opción", style: .plain, target: nil, action: nil)
        let doneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(doneButtonPressed))
        toolbar.setItems([flexibleSpaceLeft, titleButton, flexibleSpaceLeft, doneButton], animated: true)
        pickerTextField.inputAccessoryView = toolbar
        let imageView = UIImageView(image: UIImage(named: "pickerImage"))
        imageView.contentMode = .center
        imageView.frame = CGRect(x: 0, y: 0, width: imageView.frame.width + 43, height: imageView.frame.height)
        pickerTextField.rightView = imageView
        pickerTextField.rightViewMode = .always
    }

    @objc func doneButtonPressed() {
        pickerTextField.resignFirstResponder()
    }
}

extension NewCardInformationViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return salutations.count
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return salutations[row]
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        pickerTextField.text = salutations[row]
    }
}
