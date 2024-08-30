//
//  CardHomeComponentCollectionViewCell.swift
//  UMH
//
//  Created by Daniel Vázquez on 29/08/24.
//

import UIKit

class CardHomeComponentCollectionViewCell: NibDesignableCollectionViewCell, CellConfigurable {
    
    @IBOutlet weak var mainBackground: UIView!
    @IBOutlet weak var cardTitleLabel: UILabel!
    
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
        
    }
}

extension CardHomeComponentCollectionViewCell {
    private func setupUI() {
        mainBackground.backgroundColor = UIColor(fromHex: "#273B80")
        mainBackground.layer.cornerRadius = 20.0
        mainBackground.layer.masksToBounds = false
        cardTitleLabel.textColor = UIColor.white
    }
}
