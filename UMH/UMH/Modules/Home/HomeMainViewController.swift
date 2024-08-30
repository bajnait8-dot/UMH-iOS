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

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchStatistics()
    }

    @IBAction func navigationBarAction(_ sender: Any) {
        
    }
}

extension HomeMainViewController {
    private func setupUI() {
        cardsPlanConfiguration()
        configureCollectionView()
    }
    
    private func fetchStatistics() {
        viewModel?.getStatistics(completion: { error in
            if let error = error {
                print("Error en la request")
            } else {
                print("Request exitosa")
            }
        })
    }

    private func configureCollectionView() {
        cardsCollectionView.register(CardHomeComponentCollectionViewCell.self, forCellWithReuseIdentifier: "CardHomeComponentCollectionViewCell")
        cardsCollectionView.delegate = self
        cardsCollectionView.dataSource = self
    }
    
    private func cardsPlanConfiguration() {
        let viewInfos: [ViewInfo] = [
            ViewInfo(view: cardsView, label: cardsLabel, text: "Cartas 0/5", backgroundColor: UIColor(fromHex: "#E1E8FB")),
            ViewInfo(view: contactsView, label: contactsLabel, text: "Contactos 2/5", backgroundColor: UIColor(fromHex: "#E1E8FB")),
            ViewInfo(view: familiarView, label: familiarLabel, text: "Familiares 2/5", backgroundColor: UIColor(fromHex: "#E1E8FB")),
            ViewInfo(view: giftsView, label: giftsLabel, text: "Regalos 2/5", backgroundColor: UIColor(fromHex: "#E1E8FB")),
            ViewInfo(view: notesView, label: notesLabel, text: "Notas 5/5", backgroundColor: UIColor(fromHex: "#F3D2D2"))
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
        }
    }
}

extension HomeMainViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 4
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CardHomeComponentCollectionViewCell", for: indexPath) as! CardHomeComponentCollectionViewCell
        cell.configure(with: nil)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 157, height: 81)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 0)
    }
}
