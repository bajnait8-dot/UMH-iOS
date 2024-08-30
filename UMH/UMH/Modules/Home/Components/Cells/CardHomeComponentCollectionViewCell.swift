//
//  CardHomeComponentCollectionViewCell.swift
//  UMH
//
//  Created by Daniel Vázquez on 29/08/24.
//

import UIKit

protocol CardHomeComponentCollectionViewCellDelegate: AnyObject {
    func didTapCard(withInformation cardInformation: CardsResponseData)
}

class CardHomeComponentCollectionViewCell: NibDesignableCollectionViewCell, CellConfigurable {
    
    @IBOutlet weak var mainBackground: UIView!
    @IBOutlet weak var cardTitleLabel: UILabel!
    
    weak var delegate: CardHomeComponentCollectionViewCellDelegate?
    private var cardInformation: CardsResponseData?
    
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
        if let card = object as? CardsResponseData {
            cardTitleLabel.text = card.cardTitle
            cardInformation = card
        }
    }
    
    @IBAction func didTapCardDetailsAction(_ sender: Any) {
        if let cardInformation = cardInformation {
            delegate?.didTapCard(withInformation: cardInformation)
        }
    }
}

extension CardHomeComponentCollectionViewCell {
    private func setupUI() {
        mainBackground.backgroundColor = UIColor(fromHex: "#273B80")
        mainBackground.layer.cornerRadius = 20.0
        mainBackground.layer.masksToBounds = false
        cardTitleLabel.textColor = UIColor.white
        cardTitleLabel.font = UIFont.interFont(weight: .bold, ofSize: 16.0)
    }
}

