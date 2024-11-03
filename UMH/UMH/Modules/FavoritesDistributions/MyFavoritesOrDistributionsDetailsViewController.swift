//
//  MyFavouritesAndDistributionsDetailsViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 28/01/24.
//

import UIKit

class MyFavoritesOrDistributionsDetailsViewController: UIViewController {
    
    @IBOutlet weak var titleHeader: UILabel!
    @IBOutlet weak var firstStack: UIStackView!
    @IBOutlet weak var firstTitle: UILabel!
    @IBOutlet weak var firstTextField: UMHCustomTextField!
    @IBOutlet weak var secondStack: UIStackView!
    @IBOutlet weak var secondTitle: UILabel!
    @IBOutlet weak var secondTextField: UMHCustomTextField!
    @IBOutlet weak var thirdStack: UIStackView!
    @IBOutlet weak var thirdTitle: UILabel!
    @IBOutlet weak var thirdTextField: UMHCustomTextField!
    @IBOutlet weak var fourthStack: UIStackView!
    @IBOutlet weak var fourthTitle: UILabel!
    @IBOutlet weak var fourthTextField: UMHCustomTextField!
    @IBOutlet weak var deleteButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var fiveStack: UIStackView!
    @IBOutlet weak var fiveLabel: UILabel!
    @IBOutlet weak var fiveTextField: UITextView!
    
    var flowType: InformationListGenericType = .familiarInformation
    var viewModel: InformationListGenericViewModel?
    
    // Original values
    var idToDeleteOrUpdate: String?
    var zeroValue: String?
    var firstValue: String?
    var secondValue: String?
    var thirdvalue: String?
    var fourthValue: String?
    var fiveValue: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    @IBAction func deleteAction(_ sender: Any) {
        switch flowType {
        case .distributions:
            deleteAction {
                self.deleteDistribution()
            }
        case .favorites:
            deleteAction {
                self.deleteFavorite()
            }
        default:
            break
        }
    }
    
    @IBAction func backAction(_ sender: Any) {
        dataHasChanged()
    }
}

extension MyFavoritesOrDistributionsDetailsViewController {
    private func setupUI() {
        switch flowType {
        case .distributions:
            fourthStack.isHidden = false
            fiveStack.isHidden = true
            titleHeader.text = NSLocalizedString("distributionDetailTitle", comment: "")
            firstTitle.text = NSLocalizedString("distributionDetailFirstOptionTItle", comment: "")
            secondTitle.text = NSLocalizedString("distributionDetailSecondOptionTitle", comment: "")
            thirdTitle.text = NSLocalizedString("distributionDetailThirdOptionTitle", comment: "")
            fourthTitle.text = NSLocalizedString("distributionDetailFourthOptionTItle", comment: "")
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            deleteButton.setTitle(NSLocalizedString("memberDetailsDelete", comment: ""), for: .normal)
            
            firstTextField.text = firstValue
            secondTextField.text = secondValue
            thirdTextField.text = "$\(thirdvalue ?? "")"
            fourthTextField.text = fourthValue
        case .favorites:
            fourthStack.isHidden = true
            thirdStack.isHidden = true
            titleHeader.text = NSLocalizedString("favoriteDetailTitle", comment: "")
            firstTitle.text = NSLocalizedString("favoriteDetailFirstOptionTitle", comment: "")
            secondTitle.text = NSLocalizedString("favoriteDetailSecondOptionTItle", comment: "")
            thirdTitle.text = NSLocalizedString("favoriteDetailThirdOptiionTitle", comment: "")
            backButton.setTitle(NSLocalizedString("backButton", comment: ""), for: .normal)
            deleteButton.setTitle(NSLocalizedString("memberDetailsDelete", comment: ""), for: .normal)
            firstTextField.text = firstValue
            secondTextField.text = secondValue
            fiveTextField.text = thirdvalue
            fiveTextField.layer.borderWidth = 2.0
            fiveTextField.layer.borderColor = UIColor(hex: "#EEEEF2").cgColor
            fiveTextField.layer.cornerRadius = 20.0
        default:
            break
        }
    }
    
    private func dataHasChanged() {
        if hasDataChanged() {
            self.showConfirmationAlert(title: NSLocalizedString("alertModifyDataTitle", comment: ""), message: NSLocalizedString("alertModifyDataMessage", comment: ""), confirmButtonTitle: NSLocalizedString("alertModifyDataButtonTitle", comment: ""), cancelButtonTitle: NSLocalizedString("alertModifyDataButtonCancelTitle", comment: ""), confirmActionHandler: {
                self.updateData()
            }, cancelAction: {
                self.hideLoader()
                self.navigationController?.popViewController(animated: true)
            })
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    private func hasDataChanged() -> Bool {
        let trimmedFirstValue = firstValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedFirstText = firstTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        let trimmedSecondValue = secondValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedSecondText = secondTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        let trimmedThirdValue = thirdvalue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedThirdText = thirdTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        let trimmedFourthValue = fourthValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedFourthText = fourthTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        let trimmedFiveValue = fiveValue?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedFiveText = fiveTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        return trimmedFirstValue != trimmedFirstText ||
               trimmedSecondValue != trimmedSecondText ||
               trimmedThirdValue != trimmedThirdText ||
               trimmedFourthValue != trimmedFourthText ||
               trimmedFiveValue != trimmedFiveText
    }
    
    private func updateData() {
        showLoader()
        switch flowType {
        case .distributions:
            updateDistribution()
        case .favorites:
            updateFavorite()
        default:
            break
        }
    }
    
    private func updateFavorite() {
        let title = firstTextField.text
        let category = secondTextField.text
        let note = thirdTextField.text
        let type = zeroValue
        viewModel?.updateFavorite(favoriteID: idToDeleteOrUpdate ?? "", favoriteTitle: title ?? "", favoriteType: type ?? "", favoriteCategory: category ?? "", favoriteNote: note ?? "", completion: { error in
            DispatchQueue.main.async {
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        })
    }
    
    private func updateDistribution() {
        let distributionTo = firstTextField.text
        let distributionRelation = secondTextField.text
        let distributionAmmmount = thirdTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines).first == "$" ? String(thirdTextField.text?.dropFirst() ?? "") : thirdTextField.text
        let distributionReason = fourthTextField.text
        viewModel?.updateDistribution(distributionID: idToDeleteOrUpdate ?? "", distributionTo: distributionTo ?? "", distributionAmmount: distributionAmmmount ?? "", distributionReason: distributionReason ?? "", distributionRelationShip: distributionRelation ?? "", completion: { error in
            DispatchQueue.main.async {
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        })
    }
    
    private func deleteAction(confirmAction: @escaping () -> Void) {
        let alert = UIAlertController(title: NSLocalizedString("memberDetailsAreYouSureToDeleteWarning", comment: ""), message: NSLocalizedString("memberDetailsAreYouSureToDelete", comment: ""), preferredStyle: .alert)
        let yesAction = UIAlertAction(title: NSLocalizedString("memberDetailsmemberDetailsAreYouSureToDeleteYes", comment: ""), style: .destructive) { _ in
            confirmAction()
        }
        
        let noAction = UIAlertAction(title: NSLocalizedString("memberDetailsmemberDetailsAreYouSureToDeleteYesNo", comment: ""), style: .cancel, handler: nil)
        alert.addAction(yesAction)
        alert.addAction(noAction)
        present(alert, animated: true, completion: nil)
    }
    
    private func deleteFavorite() {
        showLoader()
        viewModel?.deleteFavorite(favoriteID: idToDeleteOrUpdate ?? "", completion: { error in
            DispatchQueue.main.async {
                self.hideLoader()
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        })
    }
    
    private func deleteDistribution() {
        showLoader()
        viewModel?.deleteDistribution(distributionID: idToDeleteOrUpdate ?? "", completion: { error in
            DispatchQueue.main.async {
                self.hideLoader()
                if let error = error {
                    self.showSimpleErrorAlert(title: "Error", message: error.localizedDescription, buttonTitle: "Ok")
                } else {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        })
    }
}
