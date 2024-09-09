//
//  AddCardHomeComponentCollectionViewCell.swift
//  UMH
//
//  Created by Daniel Vázquez on 29/08/24.
//

import UIKit

protocol AddCardHomeComponentDelegate: AnyObject {
    func didTapAddLetter()
}

class AddCardHomeComponentCollectionViewCell: NibDesignableCollectionViewCell, CellConfigurable {
    
    @IBOutlet weak var addLetterButton: UIButton!
    @IBOutlet weak var viewContainer: UIView!
    
    weak var delegate: AddCardHomeComponentDelegate?
    
    override class func awakeFromNib() {
        super.awakeFromNib()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    func configure(with object: Any?) {
        setupUI()
    }
    
    @IBAction func addLetterAction(_ sender: Any) {
        delegate?.didTapAddLetter()
    }
}

extension AddCardHomeComponentCollectionViewCell {
    private func setupUI() {
        viewContainer.backgroundColor = UIColor(fromHex: "#E1E8FB")
        viewContainer.layer.cornerRadius = 20
        viewContainer.layer.masksToBounds = false
        addLetterButton.setTitle(NSLocalizedString("addLetterBanner", comment: ""), for: .normal)
        addLetterButton.titleLabel?.font = UIFont.interFont(weight: .bold, ofSize: 18.0)
        addLetterButton.titleLabel?.textColor = UIColor(fromHex: "#273B80")
    }
}
