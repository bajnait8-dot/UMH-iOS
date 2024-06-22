//
//  RoundedInformationCollectionViewCell.swift
//  UMH
//
//  Created by Daniel Vázquez on 29/01/24.
//

import UIKit

enum RoudedInformationCellType {
    case generic
}

class RoundedInformationCollectionViewCell: NibDesignableCollectionViewCell, CellConfigurable {
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var backgroundMainView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    
    var type: InformationListGenericType = .familiarInformation
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
}

extension RoundedInformationCollectionViewCell {
    func configure(with object: Any?) {
        // Add configuration here
    }
    
    private func setupUI() {
        mainView.backgroundColor = .clear
        backgroundMainView.backgroundColor = UIColor(fromHex: "#D9D9D9")
        backgroundMainView.layer.cornerRadius = 20
    }
    
    func updateType(_ newType: InformationListGenericType) {
        type = newType
        setupUI()
    }
}
