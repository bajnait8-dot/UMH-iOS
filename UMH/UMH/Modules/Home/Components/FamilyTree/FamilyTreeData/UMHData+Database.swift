//
//  BibleData+Database.swift
//  Bible
//
//  Created by Jun Ke on 7/31/19.
//  Copyright © 2019 Pierre Beasley. All rights reserved.
//

import Foundation

class UMHFamiliarTreeData {
    
    private(set) static var database: OpaquePointer?
    private(set) static var textDatabases: [UMHDataVersion : OpaquePointer?] = [:]
    
    static func load() {
        self.database = SQLiteHandler.loadDatabase(name: "BibleData", type: "db")
    }
    
    static func testament(bookEnglish: String) -> UMHVerseTag.UMHDataTypes {
        guard let index = self.wholeBibleNames.firstIndex(of: bookEnglish) else { return .OldTestament }
        if index < self.numBooksOldTestament {
            return .OldTestament
        }
        return .NewTestament
    }
    
    static func brief(osisRef: String) -> String? {
        if let db = self.database {
            let statement = "SELECT brief FROM BookBrief WHERE osisRef = '\(osisRef)';"
            let queryStatement = SQLiteHandler.queryNeedFinalize(database: db, statement: statement)
            if queryStatement != nil {
                let brief = SQLiteHandler.string(queryStatement: queryStatement, index: 0)
                SQLiteHandler.finalize(queryStatement: queryStatement)
                return brief.replacingOccurrences(of: "\\t", with: "")
            }
            SQLiteHandler.finalize(queryStatement: queryStatement)
        }
        return nil
    }
    
}

