//
//  EdgeLayer.swift
//  UMH
//
//  Created by Daniel Vázquez on 04/09/24.
//

import UIKit

class EdgeLayer: CAShapeLayer {
    
    var source: Int!
    var destination: Int!
    var rank: Rank!
    
    static let rank_alpha: [Rank : Float] = [
        Rank.low : 0.5,
        Rank.medium : 0.7,
        Rank.high : 1.0
    ]
    
    static let rank_line_width: [Rank : CGFloat] = [
        Rank.low : 3,
        Rank.medium : 4,
        Rank.high : 5
    ]
    
    override init() {
        super.init()
        self.bounds = CGRect.init(x: 0, y: 0, width: 100, height: 10)
        self.path = CGPath.init(rect: self.bounds, transform: nil)
        self.rank = .medium
        self.anchorPoint = CGPoint.init(x: 0, y: 0)
        self.contentsScale = UIScreen.main.scale
    }
    
    override init(layer: Any) {
        super.init(layer: layer)
    }
    
    func setRank(_ rank: Rank) {
        self.rank = rank
        self.opacity = EdgeLayer.rank_alpha[self.rank] ?? 1.0
        self.lineWidth = EdgeLayer.rank_line_width[self.rank] ?? 4
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func adjust_orientation(src_layer s_layer: CharacterLayer, des_layer d_layer: CharacterLayer, relationship: Relationship?) {
        self.position = CGPoint.init(x: min(s_layer.frame.midX, d_layer.frame.midX), y: min(s_layer.frame.midY, d_layer.frame.midY))
        self.bounds = CGRect.init(x: 0, y: 0, width: abs(s_layer.frame.midX - d_layer.frame.midX), height: abs(s_layer.frame.midY - d_layer.frame.midY))
        let slope = (s_layer.frame.midY - d_layer.frame.midY) / (s_layer.frame.midX - d_layer.frame.midX)
        if let rl = relationship {
            self.strokeColor = rl.color.cgColor
            //line path
            let path = UIBezierPath.init()
            if slope.sign == .plus {
                path.move(to: .zero)
                path.addLine(to: CGPoint.init(x: self.bounds.maxX, y: self.bounds.maxY))
                path.close()
            } else {
                path.move(to: CGPoint.init(x: self.bounds.minX, y: self.bounds.maxY))
                path.addLine(to: .init(x: self.bounds.maxX, y: self.bounds.minY))
                path.close()
            }
            self.path = path.cgPath
            //transform text
        } else {
            //line path
            let path = UIBezierPath.init()
            if slope.sign == .plus {
                path.move(to: .zero)
                path.addLine(to: CGPoint.init(x: self.bounds.maxX, y: self.bounds.maxY))
                path.close()
            } else {
                path.move(to: CGPoint.init(x: self.bounds.minX, y: self.bounds.maxY))
                path.addLine(to: .init(x: self.bounds.maxX, y: self.bounds.minY))
                path.close()
            }
            self.path = path.cgPath
        }
        self.zPosition = 100
    }
    
    enum Rank {
        case low
        case medium
        case high
    }
}
