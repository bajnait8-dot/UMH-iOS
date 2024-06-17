//
//  InformationCardGenericCell.swift
//  UMH
//
//  Created by Daniel Vázquez on 19/01/24.
//

import UIKit

protocol InformationCardGenericCellDelegate: AnyObject {
    func didTapCardListButton()
    func didTapLovedButton()
    func didTapRegisteredContactsAddContact()
    func didTapNewDistribution()
    func didTapNewFavourite()
    func didTapNewGift()
    func didTapNotesAndMoreStuffButton()
    func didTapUnfinishedTasks()
    func didTapFamiliarInformation(familyMember: FamilyMembersResponseData)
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
    
    var currentObject: Any?
    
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
        switch type {
        case .yourCardsList:
            delegate?.didTapCardListButton()
        case .yourLovedOnes:
            delegate?.didTapLovedButton()
        case .yourRegisteredContacts:
            delegate?.didTapRegisteredContactsAddContact()
        case .distributions:
            delegate?.didTapNewDistribution()
        case .newFavourite:
            delegate?.didTapNewFavourite()
        case .newGift:
            delegate?.didTapNewGift()
        case .notesAndMoreStuff:
            delegate?.didTapNotesAndMoreStuffButton()
        case .unfinishedTasks:
            delegate?.didTapUnfinishedTasks()
        case .familiarInformation:
            if let familyMember = currentObject as? FamilyMembersResponseData {
                delegate?.didTapFamiliarInformation(familyMember: familyMember)
            }
        }
    }
}

extension InformationCardGenericCell {
    func configure(with object: Any?) {
        currentObject = object
        switch type {
        case .yourCardsList:
            break
        case .yourLovedOnes:
            break
        case .yourRegisteredContacts:
            break
        case .distributions:
            break
        case .newFavourite:
            break
        case .newGift:
            break
        case .notesAndMoreStuff:
            break
        case .unfinishedTasks:
            break
        case .familiarInformation:
            if let familyMember = object as? FamilyMembersResponseData {
                titleLabel.text = familyMember.relationship ?? "No relationship"
                subTitleLabel.text = familyMember.name ?? "No name"
                initialsLabel.text = familyMember.name?.initial() ?? "N"
            }
        }
    }
    
    final func setupUI() {
        switch type {
        case .yourCardsList:
            initialsView.isHidden = true
            initialsLabel.isHidden = true
            imageView.image = UIImage(named: "cardImageLock")
        case .yourLovedOnes:
            imageView.isHidden = true
            initialsView.isHidden = false
            initialsLabel.isHidden = false
            initialsLabel.text = "D"
            initialsView.layoutIfNeeded()
            initialsLabel.layer.cornerRadius = initialsLabel.bounds.width / 2
            initialsLabel.clipsToBounds = true
            initialsView.backgroundColor = UIColor(fromHex: "#80C4D3")
            initialsView.layoutIfNeeded()
            initialsView.layer.cornerRadius = initialsView.bounds.width / 2
            initialsView.clipsToBounds = true
            initialsLabel.font = UIFont(name: "Inter", size: 14.0)
            initialsLabel.textColor = .white
        case .yourRegisteredContacts:
            imageView.isHidden = true
            initialsView.isHidden = false
            initialsLabel.isHidden = false
            initialsLabel.text = "D"
            initialsView.layoutIfNeeded()
            initialsLabel.layer.cornerRadius = initialsLabel.bounds.width / 2
            initialsLabel.clipsToBounds = true
            initialsView.backgroundColor = UIColor(fromHex: "#80C4D3")
            initialsView.layoutIfNeeded()
            initialsView.layer.cornerRadius = initialsView.bounds.width / 2
            initialsView.clipsToBounds = true
            initialsLabel.font = UIFont(name: "Inter", size: 14.0)
            initialsLabel.textColor = .white
        case .distributions:
            imageView.isHidden = true
            initialsView.isHidden = false
            initialsLabel.isHidden = false
            initialsView.layoutIfNeeded()
            initialsLabel.layer.cornerRadius = initialsLabel.bounds.width / 2
            initialsLabel.clipsToBounds = true
            initialsView.backgroundColor = UIColor(fromHex: "#1B1B3A")
            initialsView.layoutIfNeeded()
            initialsView.layer.cornerRadius = initialsView.bounds.width / 2
            initialsView.clipsToBounds = true
            initialsLabel.font = UIFont(name: "Inter", size: 14.0)
            initialsLabel.textColor = .white
        case .newFavourite:
            imageView.isHidden = true
            initialsView.isHidden = false
            initialsLabel.isHidden = false
            initialsView.layoutIfNeeded()
            initialsLabel.layer.cornerRadius = initialsLabel.bounds.width / 2
            initialsLabel.clipsToBounds = true
            initialsView.backgroundColor = UIColor(fromHex: "#1B1B3A")
            initialsView.layoutIfNeeded()
            initialsView.layer.cornerRadius = initialsView.bounds.width / 2
            initialsView.clipsToBounds = true
            initialsLabel.font = UIFont(name: "Inter", size: 14.0)
            initialsLabel.textColor = .white
        case .newGift:
            imageView.image = UIImage(named: "addCard")
            initialsView.isHidden = true
            initialsLabel.isHidden = true
        case .notesAndMoreStuff:
            break
        case .unfinishedTasks:
            initialsView.isHidden = false
            initialsLabel.isHidden = true
            imageView.isHidden = true
            initialsView.backgroundColor = UIColor(fromHex: "#1B1B3A")
            initialsView.layoutIfNeeded()
            initialsView.layer.cornerRadius = initialsView.bounds.width / 2
            initialsView.clipsToBounds = true
        case .familiarInformation:
            initialsView.isHidden = false
            initialsLabel.isHidden = false
            initialsLabel.textColor = UIColor(fromHex: "#FFFFFF")
            imageView.isHidden = true
            initialsView.backgroundColor = UIColor(fromHex: "#ADC4E8")
            initialsView.layoutIfNeeded()
            initialsView.layer.cornerRadius = initialsView.bounds.width / 2
            initialsView.clipsToBounds = true
        }
    }
    
    func updateType(_ newType: InformationListGenericType) {
        type = newType
        setupUI()
    }
}
