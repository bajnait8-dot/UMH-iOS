//
//  HomeMainViewController.swift
//  UMH
//
//  Created by Daniel Vázquez on 18/01/24.
//

import UIKit

struct ViewInfo {
    let view: UIView
    let label: UILabel
    let text: String
    let backgroundColor: UIColor
}

class HomeMainViewController: UIViewController {

    @IBOutlet weak var navigationBar: UIView!
    @IBOutlet weak var navigationBarButton: UIButton!
    @IBOutlet weak var bannerImage: UIImageView!
    @IBOutlet weak var firstTitle: UILabel!
    @IBOutlet weak var cardsCollectionView: UICollectionView!
    @IBOutlet weak var umhPlanLabel: UILabel!
    @IBOutlet weak var cardsView: UIView!
    @IBOutlet weak var cardsLabel: UILabel!
    @IBOutlet weak var contactsView: UIView!
    @IBOutlet weak var contactsLabel: UILabel!
    @IBOutlet weak var familiarView: UIView!
    @IBOutlet weak var familiarLabel: UILabel!
    @IBOutlet weak var giftsView: UIView!
    @IBOutlet weak var giftsLabel: UILabel!
    @IBOutlet weak var notesView: UIView!
    @IBOutlet weak var notesLabel: UILabel!
    @IBOutlet weak var myPlanLink: UILabel!

    var viewModel: HomeMainViewModel?
    private var loaderView: UIView!

    override func viewDidLoad() {
        super.viewDidLoad()
        setupBasicLoader()
        setupUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchStatistics()
    }

    @IBAction func navigationBarAction(_ sender: Any) {
        let profileMainHelpOptionsVC = ViewControllerFactory.profileMainHelpOptions(delegate: self)
        addChild(profileMainHelpOptionsVC)
        profileMainHelpOptionsVC.view.frame = CGRect(x: 0, y: -self.view.frame.height, width: self.view.frame.width, height: self.view.frame.height)
        self.view.addSubview(profileMainHelpOptionsVC.view)
        profileMainHelpOptionsVC.didMove(toParent: self)
        let swipeUpGesture = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeUp(_:)))
        swipeUpGesture.direction = .up
        profileMainHelpOptionsVC.view.addGestureRecognizer(swipeUpGesture)
        UIView.animate(withDuration: 0.5, animations: {
            profileMainHelpOptionsVC.view.frame = CGRect(x: 0, y: 0, width: self.view.frame.width, height: self.view.frame.height)
        })
    }
}

extension HomeMainViewController {
    private func setupUI() {
        cardsPlanConfiguration()
        configureCollectionView()
        firstTitle.font = UIFont.interFont(weight: .bold, ofSize: 16.0)
        firstTitle.textColor = UIColor(fromHex: "#050835")
        firstTitle.text = NSLocalizedString("lettersFirst", comment: "")
        umhPlanLabel.text = NSLocalizedString("umhPlanText", comment: "")
        umhPlanLabel.font = UIFont.interFont(weight: .bold, ofSize: 16.0)
        umhPlanLabel.textColor = UIColor(fromHex: "#050835")
        myPlanLink.text = NSLocalizedString("myUMHPlanURL", comment: "")
        myPlanLink.font = UIFont.interFont(weight: .bold, ofSize: 16.0)
        myPlanLink.textColor = UIColor(fromHex: "#050835")
    }
    
    private func fetchStatistics() {
        showBasicLoader()
        viewModel?.getStatistics(completion: { [weak self] error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Error on request: \(error)")
                    self?.hideBasicLoader()
                } else {
                    self?.updateLabelsWithStatistics()
                }
            }
        })
        
        viewModel?.getAllCards(completion: { [weak self] error in
            DispatchQueue.main.async {
                if let error = error {
                    self?.hideBasicLoader()
                    print("Error on request: \(error)")
                } else {
                    self?.cardsCollectionView.reloadData()
                }
            }
        })
    }
    
    private func setupBasicLoader() {
        loaderView = UIView(frame: UIScreen.main.bounds)
        loaderView?.backgroundColor = UIColor.white.withAlphaComponent(1.0)
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.center = loaderView!.center
        activityIndicator.startAnimating()
        loaderView?.addSubview(activityIndicator)
        UIApplication.shared.keyWindowInConnectedScenes?.addSubview(loaderView!)
        loaderView?.isHidden = true
    }
    
    private func showBasicLoader() {
        loaderView?.isHidden = false
    }
    
    private func hideBasicLoader() {
        loaderView?.isHidden = true
    }
    
    @objc func handleSwipeUp(_ gesture: UISwipeGestureRecognizer) {
        guard let swipedView = gesture.view else { return }
        UIView.animate(withDuration: 0.5, animations: {
            swipedView.frame = CGRect(x: 0, y: -self.view.frame.height, width: self.view.frame.width, height: self.view.frame.height)
        }, completion: { _ in
            swipedView.removeFromSuperview()
        })
    }

    private func configureCollectionView() {
        cardsCollectionView.register(CardHomeComponentCollectionViewCell.self, forCellWithReuseIdentifier: "CardHomeComponentCollectionViewCell")
        cardsCollectionView.register(AddCardHomeComponentCollectionViewCell.self, forCellWithReuseIdentifier: "AddCardHomeComponentCollectionViewCell")
        cardsCollectionView.delegate = self
        cardsCollectionView.dataSource = self
    }
    
    private func updateLabelsWithStatistics() {
        guard let statistics = viewModel?.statisticsModel else { return }
        DispatchQueue.main.async {
            self.cardsLabel.text = "\(NSLocalizedString("lettersFirst", comment: "")) \(statistics.letters ?? 0)/5"
            self.contactsLabel.text = "\(NSLocalizedString("homeContactsSection", comment: "")) \(statistics.contacts ?? 0)/5"
            self.familiarLabel.text = "\(NSLocalizedString("homeFamiliarSection", comment: "")) \(statistics.family ?? 0)/5"
            self.giftsLabel.text = "\(NSLocalizedString("homeGiftsSection", comment: "")) \(statistics.gifts ?? 0)/5"
            self.notesLabel.text = "\(NSLocalizedString("homeNotesSection", comment: "")) \(statistics.notes ?? 0)/5"
        }
        hideBasicLoader()
    }
    
    private func cardsPlanConfiguration() {
        let viewInfos: [ViewInfo] = [
            ViewInfo(view: cardsView, label: cardsLabel, text: "", backgroundColor: UIColor(fromHex: "#E1E8FB")),
            ViewInfo(view: contactsView, label: contactsLabel, text: "", backgroundColor: UIColor(fromHex: "#E1E8FB")),
            ViewInfo(view: familiarView, label: familiarLabel, text: "", backgroundColor: UIColor(fromHex: "#E1E8FB")),
            ViewInfo(view: giftsView, label: giftsLabel, text: "", backgroundColor: UIColor(fromHex: "#E1E8FB")),
            ViewInfo(view: notesView, label: notesLabel, text: "", backgroundColor: UIColor(fromHex: "#F3D2D2"))
        ]
        
        for viewInfo in viewInfos {
            viewInfo.view.backgroundColor = viewInfo.backgroundColor
            viewInfo.view.layer.cornerRadius = 20
            viewInfo.view.layer.shadowColor = UIColor.black.cgColor
            viewInfo.view.layer.shadowOffset = CGSize(width: 0, height: 2)
            viewInfo.view.layer.shadowOpacity = 0.1
            viewInfo.view.layer.shadowRadius = 4
            
            let maskLayer = CAShapeLayer()
            maskLayer.path = UIBezierPath(roundedRect: viewInfo.view.bounds, cornerRadius: 20).cgPath
            viewInfo.view.layer.mask = maskLayer
            viewInfo.view.clipsToBounds = false
            
            viewInfo.label.text = viewInfo.text
            viewInfo.label.font = UIFont.interFont(weight: .bold, ofSize: 16.0)
        }
    }
}

extension HomeMainViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return (viewModel?.cardsListModel.count ?? 0) > 0 ? (viewModel?.cardsListModel.count ?? 0) : 1
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if (viewModel?.cardsListModel.count ?? 0) == 0 {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AddCardHomeComponentCollectionViewCell", for: indexPath) as! AddCardHomeComponentCollectionViewCell
            cell.delegate = self
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CardHomeComponentCollectionViewCell", for: indexPath) as! CardHomeComponentCollectionViewCell
            let card = viewModel?.cardsListModel[indexPath.item]
            cell.delegate = self
            cell.configure(with: card)
            return cell
        }
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 157, height: 81)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 0)
    }
}

extension HomeMainViewController: AddCardHomeComponentDelegate {
    func didTapAddLetter() {
        let vc = ViewControllerFactory.newCard1sthStep
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension HomeMainViewController: CardHomeComponentCollectionViewCellDelegate {
    func didTapCard(withInformation cardInformation: CardsResponseData) {
        let vc = ViewControllerFactory.cardDetails(currentCardID: cardInformation.cardID ?? "", cardFamiliarText: cardInformation.cardFamiliar ?? "", cardTitleText: cardInformation.cardTitle ?? "", cardFileURL: cardInformation.cardFileURL ?? "", cardMessage: cardInformation.cardMessage ?? "")
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension HomeMainViewController: ProfileMainHelpOptionsDelegate {
    func didTapClose() {
        if let profileMainHelpOptionsVC = children.first(where: { $0 is ProfileMainHelpOptionsViewController }) {
            UIView.animate(withDuration: 0.5, animations: {
                profileMainHelpOptionsVC.view.frame = CGRect(x: 0, y: -self.view.frame.height, width: self.view.frame.width, height: self.view.frame.height)
            }, completion: { _ in
                profileMainHelpOptionsVC.view.removeFromSuperview()
                profileMainHelpOptionsVC.removeFromParent()
            })
        }
    }
}
