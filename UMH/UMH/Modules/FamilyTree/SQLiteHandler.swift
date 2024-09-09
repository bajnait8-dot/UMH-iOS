//
//  SQLiteHandler.swift
//  UMH
//
//  Created by Daniel Vázquez on 04/09/24.
//

import SQLite3
import Foundation

class SQLiteHandler {
    
    // Load the database from the bundle
    static func loadDatabase(name: String, type: String) -> OpaquePointer? {
        guard let path = Bundle.main.path(forResource: name, ofType: type) else {
            print("Path for \(name).\(type) not found")
            return nil
        }
        var db: OpaquePointer?
        if sqlite3_open(path, &db) == SQLITE_OK {
            print("Successfully opened connection to \(name).\(type) database")
        } else {
            print("Unable to open \(name).\(type) database")
            db = nil
        }
        return db
    }
    
    // Delete all rows from specified tables
    static func deleteAllData(database: OpaquePointer?, tables: [String]) {
        guard let db = database else {
            print("La base de datos no está disponible.")
            return
        }
        
        // Desactivar las restricciones de clave foránea temporalmente
        sqlite3_exec(db, "PRAGMA foreign_keys = OFF;", nil, nil, nil)
        
        // Iniciar una transacción
        sqlite3_exec(db, "BEGIN TRANSACTION;", nil, nil, nil)
        
        for table in tables {
            let deleteStatementString = "DELETE FROM \(table);"
            var deleteStatement: OpaquePointer?
            
            print("Preparando para eliminar datos de la tabla: \(table)")
            
            if sqlite3_prepare_v2(db, deleteStatementString, -1, &deleteStatement, nil) == SQLITE_OK {
                if sqlite3_step(deleteStatement) == SQLITE_DONE {
                    print("Datos eliminados con éxito de \(table)")
                } else {
                    print("No se pudieron eliminar los datos de \(table). Código de error: \(sqlite3_errcode(db))")
                    // Revertir la transacción en caso de error
                    sqlite3_exec(db, "ROLLBACK;", nil, nil, nil)
                    sqlite3_finalize(deleteStatement)
                    return
                }
            } else {
                print("No se pudo preparar la declaración DELETE para la tabla \(table). Código de error: \(sqlite3_errcode(db))")
                // Revertir la transacción en caso de error
                sqlite3_exec(db, "ROLLBACK;", nil, nil, nil)
                sqlite3_finalize(deleteStatement)
                return
            }
            
            sqlite3_finalize(deleteStatement)
            
            // Reiniciar el contador de autoincremento
            let resetAutoIncrementString = "DELETE FROM sqlite_sequence WHERE name='\(table)';"
            sqlite3_exec(db, resetAutoIncrementString, nil, nil, nil)
        }
        
        // Confirmar la transacción
        sqlite3_exec(db, "COMMIT;", nil, nil, nil)
        
        // Reactivar las restricciones de clave foránea
        sqlite3_exec(db, "PRAGMA foreign_keys = ON;", nil, nil, nil)
        
        // Verificar la eliminación contando las filas
        for table in tables {
            let countStatementString = "SELECT COUNT(*) FROM \(table);"
            var countStatement: OpaquePointer?
            if sqlite3_prepare_v2(db, countStatementString, -1, &countStatement, nil) == SQLITE_OK {
                if sqlite3_step(countStatement) == SQLITE_ROW {
                    let rowCount = sqlite3_column_int(countStatement, 0)
                    print("La tabla \(table) ahora tiene \(rowCount) filas restantes.")
                } else {
                    print("No se pudieron contar las filas en \(table). Código de error: \(sqlite3_errcode(db))")
                }
            } else {
                print("No se pudo preparar la declaración COUNT para la tabla \(table). Código de error: \(sqlite3_errcode(db))")
            }
            sqlite3_finalize(countStatement)
        }
    }
    
    // Prepare a query statement and return it if successful
    static func queryNeedFinalize(database: OpaquePointer?, statement: String) -> OpaquePointer? {
        var queryStatement: OpaquePointer? = nil
        if sqlite3_prepare_v2(database, statement, -1, &queryStatement, nil) == SQLITE_OK {
            while sqlite3_step(queryStatement) == SQLITE_ROW {
                return queryStatement
            }
        } else {
            print("query statement could not be prepared")
            print(statement)
        }
        return nil
    }
    
    // Step through query statement
    static func stepQueryStatement(_ queryStatement: OpaquePointer?) -> Bool {
        if sqlite3_step(queryStatement) == SQLITE_ROW {
            return true
        } else {
            return false
        }
    }
    
    // Finalize a query statement
    static func finalize(queryStatement: OpaquePointer?) {
        sqlite3_finalize(queryStatement)
    }
    
    // Retrieve string value from query statement
    static func string(queryStatement: OpaquePointer?, index: Int32) -> String {
        return String.init(cString: sqlite3_column_text(queryStatement, index))
    }
    
    // Retrieve optional string value from query statement
    static func stringOptional(queryStatement: OpaquePointer?, index: Int32) -> String? {
        if let cString = sqlite3_column_text(queryStatement, index) {
            return String.init(cString: cString)
        }
        return nil
    }
    
    // Retrieve integer value from query statement
    static func integer(queryStatement: OpaquePointer?, index: Int32) -> Int {
        return Int(sqlite3_column_int(queryStatement, index))
    }
}
