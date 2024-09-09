//
//  UMHData.swift
//  UMH
//
//  Created by Daniel Vázquez on 04/09/24.
//

import SQLite3
import Foundation

class UMHData {
    
    private(set) static var database: OpaquePointer?
    private(set) static var textDatabases: [UMHVersion: OpaquePointer?] = [:]
    
    static func load() {
        self.database = SQLiteHandler.loadDatabase(name: "Database", type: "db")
        cleanDataFromDatabase()
    }
    
    // MARK: - This method only is called when the user has a session
    static func configurationToParsiFamilyMembersResponsengJSON(filename: String) {
        self.database = SQLiteHandler.loadDatabase(name: "Database", type: "db")
        cleanDataFromDatabase(jsonFileName: filename)
    }
    
    // MARK: - Save JSON to local file
    static func saveJSONToDocuments(_ data: [[String: Any]], filename: String) {
        guard let fileURL = getDocumentsDirectory()?.appendingPathComponent("\(filename).json") else {
            print("Error al obtener la URL del archivo JSON")
            return
        }
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: data, options: .prettyPrinted)
            try jsonData.write(to: fileURL, options: .atomic)
            print("JSON guardado correctamente en: \(fileURL.path)")
        } catch {
            print("Error al guardar el archivo JSON: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Use UMHFamilyTree
    static func cleanDataFromDatabase(jsonFileName: String? = nil) {
        if let db = self.database {
            let tablesToClear = ["Characters"]
            SQLiteHandler.deleteAllData(database: db, tables: tablesToClear)
            
            if let jsonData = loadJSONFromDocuments(filename: jsonFileName ?? "UMHFamilyTree") {
                print("Loaded JSON data: \(jsonData)")
                insertData(from: jsonData)
                
                saveJSONToDocuments(jsonData, filename: "UMHFamilyTree")
                
                self.database = SQLiteHandler.loadDatabase(name: "Database", type: "db")
            } else {
                print("Failed to load JSON data.")
            }
        } else {
            print("Failed to load the database.")
        }
    }
    
    private static func loadJSONFromDocuments(filename: String) -> [[String: Any]]? {
        guard let fileURL = getDocumentsDirectory()?.appendingPathComponent("\(filename).json") else {
            print("Error al obtener la URL del archivo JSON")
            return nil
        }
        
        if !FileManager.default.fileExists(atPath: fileURL.path) {
            print("El archivo JSON no existe en la ruta: \(fileURL.path)")
            return nil
        }
        
        do {
            let jsonData = try Data(contentsOf: fileURL)
            let jsonObject = try JSONSerialization.jsonObject(with: jsonData, options: [])
            return jsonObject as? [[String: Any]]
        } catch {
            print("Error al cargar el JSON: \(error)")
            return nil
        }
    }
    
    private static func getDocumentsDirectory() -> URL? {
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    }
    
    static func deleteAllDataFromTable(tableName: String) {
        if let db = self.database {
            SQLiteHandler.deleteAllData(database: db, tables: [tableName])
        } else {
            print("Database not loaded.")
        }
    }
    
    static func characterName(id: Int) -> String? {
        if let db = self.database {
            let statement = "SELECT name FROM Characters WHERE id = \(id);"
            guard let queryStatement = SQLiteHandler.queryNeedFinalize(database: db, statement: statement) else {
                return nil
            }
            defer { SQLiteHandler.finalize(queryStatement: queryStatement) }
            return SQLiteHandler.string(queryStatement: queryStatement, index: 0)
        }
        return nil
    }
    
    static var characterIDs: [Int] {
        if let db = self.database {
            let statement = "SELECT id FROM Characters;"
            guard let queryStatement = SQLiteHandler.queryNeedFinalize(database: db, statement: statement) else {
                return []
            }
            defer { SQLiteHandler.finalize(queryStatement: queryStatement) }
            
            var IDs: [Int] = []
            while SQLiteHandler.stepQueryStatement(queryStatement) {
                let id = SQLiteHandler.integer(queryStatement: queryStatement, index: 0)
                IDs.append(id)
            }
            return IDs
        }
        return []
    }
    
    static func characterConnections(id: Int) -> [String: [Int]] {
        if let db = self.database {
            let statement = "SELECT parentOf, partnerOf, childOf, knows FROM Characters WHERE id = \(id);"
            guard let queryStatement = SQLiteHandler.queryNeedFinalize(database: db, statement: statement) else {
                return [:]
            }
            defer { SQLiteHandler.finalize(queryStatement: queryStatement) }
            
            var dict: [String: [Int]] = [:]
            if let parentOf = convertToInt(SQLiteHandler.stringOptional(queryStatement: queryStatement, index: 0)) {
                dict["parentOf"] = parentOf
            }
            if let partnerOf = convertToInt(SQLiteHandler.stringOptional(queryStatement: queryStatement, index: 1)) {
                dict["partnerOf"] = partnerOf
            }
            if let childOf = convertToInt(SQLiteHandler.stringOptional(queryStatement: queryStatement, index: 2)) {
                dict["childOf"] = childOf
            }
            if let knows = convertToInt(SQLiteHandler.stringOptional(queryStatement: queryStatement, index: 3)) {
                dict["knows"] = knows
            }
            return dict
        }
        return [:]
    }
    
    static func gender(id: Int) -> Int {
        if let db = self.database {
            let statement = "SELECT gender FROM Characters WHERE id = \(id);"
            guard let queryStatement = SQLiteHandler.queryNeedFinalize(database: db, statement: statement) else {
                return -1
            }
            defer { SQLiteHandler.finalize(queryStatement: queryStatement) }
            return SQLiteHandler.integer(queryStatement: queryStatement, index: 0)
        }
        return -1
    }
    
    private static func convertToInt(_ str: String?) -> [Int]? {
        return str?.components(separatedBy: ",").compactMap { Int($0) }
    }
    
    static func insertData(from json: [[String: Any]]) {
        guard let db = self.database else {
            print("Database not loaded. Make sure to initialize the database connection.")
            return
        }
        
        sqlite3_exec(db, "BEGIN TRANSACTION", nil, nil, nil)
        
        let insertStatementString = """
            INSERT OR REPLACE INTO Characters (id, name, gender, description, osisRef, birthYear, deathYear, birthPlaceID, deathPlaceID, alsoCalled, writerOf, parentOf, partnerOf, childOf, knows)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);
            """
        
        var insertStatement: OpaquePointer?
        guard sqlite3_prepare_v2(db, insertStatementString, -1, &insertStatement, nil) == SQLITE_OK else {
            print("Error preparing insert statement")
            return
        }
        
        defer {
            sqlite3_finalize(insertStatement)
            sqlite3_exec(db, "COMMIT", nil, nil, nil)
        }
        
        var successCount = 0
        var failureCount = 0
        
        for (index, item) in json.enumerated() {
            guard let id = item["id"] as? Int,
                  let name = item["name"] as? String,
                  let gender = item["gender"] as? Int,
                  let description = item["description"] as? String,
                  let osisRef = item["osisRef"] as? String
            else {
                print("Error parsing JSON item at index \(index): \(item)")
                failureCount += 1
                continue
            }
            
            sqlite3_reset(insertStatement)
            
            sqlite3_bind_int(insertStatement, 1, Int32(id))
            sqlite3_bind_text(insertStatement, 2, (name as NSString).utf8String, -1, nil)
            sqlite3_bind_int(insertStatement, 3, Int32(gender))
            sqlite3_bind_text(insertStatement, 4, (description as NSString).utf8String, -1, nil)
            sqlite3_bind_text(insertStatement, 5, (osisRef as NSString).utf8String, -1, nil)
            
            bindOptionalInt(insertStatement, 6, item["birthYear"] as? Int)
            bindOptionalInt(insertStatement, 7, item["deathYear"] as? Int)
            bindOptionalInt(insertStatement, 8, item["birthPlaceID"] as? Int)
            bindOptionalInt(insertStatement, 9, item["deathPlaceID"] as? Int)
            
            bindOptionalString(insertStatement, 10, item["alsoCalled"] as? String)
            bindOptionalString(insertStatement, 11, item["writerOf"] as? String)
            bindOptionalString(insertStatement, 12, item["parentOf"] as? String)
            bindOptionalString(insertStatement, 13, item["partnerOf"] as? String)
            bindOptionalString(insertStatement, 14, item["childOf"] as? String)
            bindOptionalString(insertStatement, 15, item["knows"] as? String)
            
            if sqlite3_step(insertStatement) == SQLITE_DONE {
                successCount += 1
            } else {
                print("Error inserting data at row \(index)")
                failureCount += 1
            }
        }
        
        print("Insertion completed: \(successCount) success(es), \(failureCount) failure(s)")
    }
    
    private static func bindOptionalInt(_ statement: OpaquePointer?, _ index: Int32, _ value: Int?) {
        if let value = value {
            sqlite3_bind_int(statement, index, Int32(value))
        } else {
            sqlite3_bind_null(statement, index)
        }
    }
    
    private static func bindOptionalString(_ statement: OpaquePointer?, _ index: Int32, _ value: String?) {
        if let value = value {
            sqlite3_bind_text(statement, index, (value as NSString).utf8String, -1, nil)
        } else {
            sqlite3_bind_null(statement, index)
        }
    }
}
