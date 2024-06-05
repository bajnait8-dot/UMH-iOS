//
//  UIFont+Extensions.swift
//  UMH
//
//  Created by Daniel Vázquez on 26/04/24.
//

import UIKit

extension UIFont {
    enum InterFontWeight: String {
        case regular = "Inter-Regular"
        case medium = "Inter-Medium"
        case bold = "Inter-Bold"
        case extraBold = "Inter-ExtraBold"
        case black = "Inter-Black"
        case extraLight = "Inter-ExtraLight"
        case light = "Inter-Light"
        case semiBold = "Inter-SemiBold"
        case thin = "Inter-Thin"
    }
    
    static func interFont(weight: InterFontWeight, ofSize fontSize: CGFloat) -> UIFont {
        return UIFont(name: weight.rawValue, size: fontSize) ?? UIFont.systemFont(ofSize: fontSize, weight: .regular)
    }
    
    func with(_ traits: UIFontDescriptor.SymbolicTraits...) -> UIFont {
        guard let descriptor = self.fontDescriptor.withSymbolicTraits(UIFontDescriptor.SymbolicTraits(traits).union(self.fontDescriptor.symbolicTraits)) else {
            return self
        }
        return UIFont(descriptor: descriptor, size: 0)
    }
}
