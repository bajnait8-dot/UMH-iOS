//
//  BibleVersion.swift
//  Bible
//
//  Created by Jun Ke on 8/19/19.
//  Copyright © 2019 Pierre Beasley. All rights reserved.
//

import UIKit

enum UMHDataVersion: String {
    case KJV = "KJV"
    case CUV_sim = "CUV SIM"
    case CUV_tra = "CUV TRA"
    case ASV = "ASV"
    case JCL = "JCL"
    case JCO = "JCO"
    case KRV = "KRV"
    case LSG = "LSG"
    case GLO = "GLO"
    case GLM = "GLM"
}

extension UMHDataVersion {
    static let all: [UMHDataVersion] = [
        .KJV, .CUV_sim, .CUV_tra, .ASV, .JCL, .JCO, .KRV, .LSG, .GLO, .GLM
    ]
    
    var literal: String {
        return bibleVersionLiteral[self]!
    }
    
    var nativeLiteral: String {
        return bibleVersionLiteralNative[self]!
    }
    
    var image: UIImage {
        return UIImage.init(named: self.rawValue)!
    }
}

let bibleVersionLiteral: [UMHDataVersion: String] = [
    UMHDataVersion.KJV: "King James Version",
    UMHDataVersion.CUV_sim: "Chinese Union Version (Simplified)",
    UMHDataVersion.CUV_tra: "Chinese Union Version (traditional)",
    UMHDataVersion.ASV: "American Standard Version",
    UMHDataVersion.JCL: "Japanese Classical",
    UMHDataVersion.JCO: "Japanese Colloquial",
    UMHDataVersion.KRV: "Korean Revised Version",
    UMHDataVersion.LSG: "French Louis Segond",
    UMHDataVersion.GLO: "German Luther Original",
    UMHDataVersion.GLM: "German Luther Modern"
]

let bibleVersionLiteralNative: [UMHDataVersion: String] = [
    UMHDataVersion.KJV: "King James Version",
    UMHDataVersion.CUV_sim: "简体和合本",
    UMHDataVersion.CUV_tra: "繁体和合本",
    UMHDataVersion.ASV: "American Standard Version",
    UMHDataVersion.JCL: "文語訳聖書",
    UMHDataVersion.JCO: "口語訳聖書",
    UMHDataVersion.KRV: "개역한글",
    UMHDataVersion.LSG: "Louis Segond",
    UMHDataVersion.GLO: "Lutherbibel (Original)",
    UMHDataVersion.GLM: "Lutherbibel (Modern)"
]


