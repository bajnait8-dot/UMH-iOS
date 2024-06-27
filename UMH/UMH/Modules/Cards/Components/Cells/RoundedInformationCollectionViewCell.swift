//
//  RoundedInformationCollectionViewCell.swift
//  UMH
//
//  Created by Daniel Vázquez on 29/01/24.
//

import UIKit

protocol RoundedInformationGenericCellDelegate: AnyObject {
    func didTapNotesAndMoreStuff(notesAndMoreStuff: NotesResponseData)
}

class RoundedInformationCollectionViewCell: NibDesignableCollectionViewCell, CellConfigurable {
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var backgroundMainView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var buttonOutet: UIButton!
    
    var type: InformationListGenericType = .notesAndMoreStuff
    var currentObject: Any?
    weak var delegate: RoundedInformationGenericCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    @IBAction func buttonAction(_ sender: Any) {
        switch type {
        case .newTask:
            break
        case .familiarInformation:
            break
        case .importantContacts:
            break
        case .cardsList:
            break
        case .newGift:
            break
        case .favorites:
            break
        case .distributions:
            break
        case .notesAndMoreStuff:
            if let note = currentObject as? NotesResponseData {
                delegate?.didTapNotesAndMoreStuff(notesAndMoreStuff: note)
            }
        }
    }
}

extension RoundedInformationCollectionViewCell {
    final func configure(with object: Any?) {
        currentObject = object
        switch type {
        case .newTask:
            break
        case .familiarInformation:
            break
        case .importantContacts:
            break
        case .cardsList:
            break
        case .newGift:
            break
        case .favorites:
            break
        case .distributions:
            break
        case .notesAndMoreStuff:
            if let notes = object as? NotesResponseData {
                titleLabel.text = notes.noteTitle
                messageLabel.text = notes.noteDescription
            }
        }
    }
    
    final func setupUI() {
        switch type {
        case .newTask:
            break
        case .familiarInformation:
            break
        case .importantContacts:
            break
        case .cardsList:
            break
        case .newGift:
            break
        case .favorites:
            break
        case .distributions:
            break
        case .notesAndMoreStuff:
            mainView.backgroundColor = .clear
            backgroundMainView.backgroundColor = UIColor(fromHex: "#D9D9D9")
            backgroundMainView.layer.cornerRadius = 20
            messageLabel.numberOfLines = 0
        }
    }
    
    final func updateType(_ newType: InformationListGenericType) {
        type = newType
        setupUI()
    }
}
