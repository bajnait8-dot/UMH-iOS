//
//  NewBannersHomeCell.swift
//  UMH
//
//  Created by Daniel Vázquez on 12/09/24.
//

import UIKit

protocol NewBannersHomeCellDelegate: AnyObject {
    func didTapBanner()
}

class NewBannersHomeCell: NibDesignableCollectionViewCell, CellConfigurable {
    
    @IBOutlet weak var mainBackground: UIView!
    @IBOutlet weak var banner: UIImageView!
    @IBOutlet weak var button: UIButton!
    
    weak var delegate: NewBannersHomeCellDelegate?
    
    func configure(with object: Any?) {
        setupUI()
    }

    @IBAction func buttonAction(_ sender: Any) {
        delegate?.didTapBanner()
    }
}

extension NewBannersHomeCell {
    private func setupUI() {
        button.setTitle("", for: .normal)
        banner.contentMode = .scaleAspectFill
        mainBackground.backgroundColor = .clear
        banner.layer.cornerRadius = 10.0
    }
}
