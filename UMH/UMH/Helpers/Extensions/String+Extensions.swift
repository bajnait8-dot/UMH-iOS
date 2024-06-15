//
//  String+Extensions.swift
//  UMH
//
//  Created by Daniel Vázquez on 01/01/24.
//

import UIKit

extension String {
    var attributedStringFromHTMLString: NSAttributedString {
        guard let data = self.data(using: String.Encoding.utf16, allowLossyConversion: false) else {
            return NSAttributedString.init(string: "unable to convert \(self)")
        }
        guard let attributedString = try? NSAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.html, .characterEncoding: String.Encoding.utf8.rawValue], documentAttributes: nil) else {
            return NSAttributedString.init(string: "unable to convert \(self)")
        }
        return attributedString
    }
    
    var mutableAttributedStringFromHTMLString: NSMutableAttributedString {
        return NSMutableAttributedString.init(attributedString: self.attributedStringFromHTMLString)
    }
    
    public var localized: String {
        let lang = currentLanguage()
        let path = Bundle.main.path(forResource: lang, ofType: "lproj")
        let bundle = Bundle(path: path!)
        return NSLocalizedString(self, tableName: nil, bundle: bundle!, value: "", comment: "")
    }
    
    public func saveLanguage(_ lang: String) {
        UserDefaults.standard.set(lang, forKey: "Locale")
        UserDefaults.standard.synchronize()
    }
    
    public func currentLanguage() -> String {
        return UserDefaults.standard.string(forKey: "Locale") ?? ""
    }
    
    public func localized(_ lang:String) ->String {
        
        let path = Bundle.main.path(forResource: lang, ofType: "lproj")
        let bundle = Bundle(path: path!)
        
        return NSLocalizedString(self, tableName: nil, bundle: bundle!, value: "", comment: "")
    }
    
    public func isValidEmail() -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: self)
    }
    
    public func isValidPhoneNumber() -> Bool {
        let phoneRegex = "^[0-9]{10}$"
        let phoneTest = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phoneTest.evaluate(with: self)
    }
    
    func initial() -> String {
        return self.components(separatedBy: " ").first?.prefix(1).uppercased() ?? "N"
    }
}
