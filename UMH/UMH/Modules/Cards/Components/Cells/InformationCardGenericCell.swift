//
//  InformationCardGenericCell.swift
//  UMH
//
//  Created by Daniel Vázquez on 19/01/24.
//

import UIKit

protocol InformationCardGenericCellDelegate: AnyObject {
    func didTapCellButton()
}

class InformationCardGenericCell: NibDesignableCollectionViewCell, CellConfigurable {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subTitleLabel: UILabel!
    @IBOutlet weak var cellButton: UIButton!
    @IBOutlet weak var initialsView: UIView!
    @IBOutlet weak var initialsLabel: UILabel!
    
    var type: InformationListGenericType = .yourCardsList
    weak var delegate: InformationCardGenericCellDelegate?
    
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
    
    @IBAction func cellButtonAction(_ sender: Any) {
        delegate?.didTapCellButton()
    }
}

extension InformationCardGenericCell {
    func configure(with object: Any?) {
        setupUI()
    }
    
    private func setupUI() {
        switch type {
        case .yourCardsList:
            initialsView.isHidden = true
            initialsLabel.isHidden = true
        case .yourLovedOnes:
            imageView.isHidden = true
            initialsView.isHidden = false
            initialsLabel.isHidden = false
            initialsLabel.text = "H"
        }
    }
    
    func updateType(_ newType: InformationListGenericType) {
        type = newType
        setupUI()
    }
}
