//
//  UMHVersion.swift
//  UMH
//
//  Created by Daniel Vázquez on 04/09/24.
//

import UIKit

enum UMHVersion: String {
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

extension UMHVersion {
    static let all: [UMHVersion] = [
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

let bibleVersionLiteral: [UMHVersion: String] = [
    UMHVersion.KJV: "King James Version",
    UMHVersion.CUV_sim: "Chinese Union Version (Simplified)",
    UMHVersion.CUV_tra: "Chinese Union Version (traditional)",
    UMHVersion.ASV: "American Standard Version",
    UMHVersion.JCL: "Japanese Classical",
    UMHVersion.JCO: "Japanese Colloquial",
    UMHVersion.KRV: "Korean Revised Version",
    UMHVersion.LSG: "French Louis Segond",
    UMHVersion.GLO: "German Luther Original",
    UMHVersion.GLM: "German Luther Modern"
]

let bibleVersionLiteralNative: [UMHVersion: String] = [
    UMHVersion.KJV: "King James Version",
    UMHVersion.CUV_sim: "简体和合本",
    UMHVersion.CUV_tra: "繁体和合本",
    UMHVersion.ASV: "American Standard Version",
    UMHVersion.JCL: "文語訳聖書",
    UMHVersion.JCO: "口語訳聖書",
    UMHVersion.KRV: "개역한글",
    UMHVersion.LSG: "Louis Segond",
    UMHVersion.GLO: "Lutherbibel (Original)",
    UMHVersion.GLM: "Lutherbibel (Modern)"
]
