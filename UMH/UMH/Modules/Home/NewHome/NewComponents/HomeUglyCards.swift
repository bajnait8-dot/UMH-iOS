//
//  HomeUglyCards.swift
//  UMH
//
//  Created by Daniel Vázquez on 12/09/24.
//

import UIKit

protocol HomeUglyCardsDelegate: AnyObject {
    func didTapCard(cell: HomeUglyCards)
}

class HomeUglyCards: NibDesignableCollectionViewCell, CellConfigurable {
    
    @IBOutlet weak var backgroundImage: UIImageView!
    @IBOutlet weak var iconImage: UIImageView!
    @IBOutlet weak var cardTitle: UILabel!
    @IBOutlet weak var buttonOutlet: UIButton!
    
    weak var delegate: HomeUglyCardsDelegate?
    
    var iconImageValue: UIImage? {
        didSet { updateUI() }
    }
    var cardTitleValue: String? {
        didSet { updateUI() }
    }
    var backgroundImageValue: UIImage? {
        didSet { updateUI() }
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupUI()
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    func configure(with object: Any?) {
        setupUI()
    }
    
    @IBAction func buttonAction(_ sender: Any) {
        delegate?.didTapCard(cell: self)
    }
}

extension HomeUglyCards {
    private func setupUI() {
        iconImage.isHidden = true
        cardTitle.isHidden = true
        updateUI()
        buttonOutlet.setTitle("", for: .normal)
    }
    
    private func updateUI() {
        backgroundImage.image = backgroundImageValue
        backgroundImage.layer.cornerRadius = 10.0
        backgroundImage.contentMode = .scaleAspectFit
        iconImage.image = iconImageValue
        cardTitle.text = cardTitleValue
    }
}
