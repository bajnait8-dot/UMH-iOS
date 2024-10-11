//
//  UMHCustomTextField.swift
//  UMH
//
//  Created by Daniel Vázquez on 07/10/24.
//

import UIKit

class UMHCustomTextField: UITextField, UITextFieldDelegate {
    
    var maxLength: Int = 0
    
    var isPasswordField: Bool = false {
        didSet {
            isSecureTextEntry = isPasswordField
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupTextField()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupTextField()
    }
    
    private func setupTextField() {
        backgroundColor = .white
        layer.cornerRadius = 25
        layer.borderWidth = 1
        layer.borderColor = UIColor(red: 0.933, green: 0.933, blue: 0.949, alpha: 1).cgColor
        
        // Adjusted padding
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: frame.height))
        leftView = paddingView
        leftViewMode = .always
        rightView = paddingView
        rightViewMode = .always
        
        font = UIFont.systemFont(ofSize: 16, weight: .regular)
        textColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1)
        
        attributedPlaceholder = NSAttributedString(
            string: placeholder ?? "",
            attributes: [
                NSAttributedString.Key.foregroundColor: UIColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1),
                NSAttributedString.Key.font: UIFont.systemFont(ofSize: 16, weight: .regular)
            ]
        )
        
        clipsToBounds = true
        delegate = self
        
        // Set a consistent height for the text field
        heightAnchor.constraint(equalToConstant: 50).isActive = true
    }
    
    @nonobjc func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        guard maxLength > 0 else {
            return true
        }
        
        let currentText = textField.text ?? ""
        let prospectiveText = (currentText as NSString).replacingCharacters(in: range, with: string)
        
        return prospectiveText.count <= maxLength
    }
    
    override func textRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.insetBy(dx: 20, dy: 0)
    }
    
    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.insetBy(dx: 20, dy: 0)
    }
    
    override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.insetBy(dx: 20, dy: 0)
    }
    
    func configureKeyboard(type: UIKeyboardType) {
        keyboardType = type
    }
}
