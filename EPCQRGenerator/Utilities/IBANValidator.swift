//
//  IBANValidator.swift
//  EPCQRGenerator
//
//  Created by Claude
//

import Foundation

struct IBANValidator {
    static func validate(_ iban: String) -> Bool {
        // Remove spaces and convert to uppercase
        let cleanedIBAN = iban.replacingOccurrences(of: " ", with: "").uppercased()
        
        // IBAN must be at least 15 characters and max 34
        guard cleanedIBAN.count >= 15 && cleanedIBAN.count <= 34 else {
            return false
        }
        
        // First two characters must be letters (country code)
        let countryCode = String(cleanedIBAN.prefix(2))
        guard countryCode.allSatisfy({ $0.isLetter }) else {
            return false
        }
        
        // Next two characters must be digits (check digits)
        let checkDigits = String(cleanedIBAN.dropFirst(2).prefix(2))
        guard checkDigits.allSatisfy({ $0.isNumber }) else {
            return false
        }
        
        // Perform mod-97 check
        return performMod97Check(cleanedIBAN)
    }
    
    static func format(_ iban: String) -> String {
        let cleaned = iban.replacingOccurrences(of: " ", with: "").uppercased()
        var formatted = ""
        
        for (index, char) in cleaned.enumerated() {
            if index > 0 && index % 4 == 0 {
                formatted += " "
            }
            formatted.append(char)
        }
        
        return formatted
    }
    
    private static func performMod97Check(_ iban: String) -> Bool {
        // Move first 4 characters to the end
        let rearranged = String(iban.dropFirst(4)) + String(iban.prefix(4))
        
        // Replace letters with numbers (A=10, B=11, ..., Z=35)
        var numericString = ""
        for char in rearranged {
            if char.isLetter {
                let value = Int(char.unicodeScalars.first!.value) - Int(("A" as UnicodeScalar).value) + 10
                numericString += String(value)
            } else {
                numericString.append(char)
            }
        }
        
        // Calculate mod 97
        return mod97(numericString) == 1
    }
    
    private static func mod97(_ numericString: String) -> Int {
        var remainder = 0
        
        for char in numericString {
            if let digit = char.wholeNumberValue {
                remainder = (remainder * 10 + digit) % 97
            }
        }
        
        return remainder
    }
    
    // Country-specific IBAN lengths for additional validation
    static let ibanLengths: [String: Int] = [
        "AD": 24, "AE": 23, "AL": 28, "AT": 20, "AZ": 28, "BA": 20, "BE": 16,
        "BG": 22, "BH": 22, "BR": 29, "BY": 28, "CH": 21, "CR": 22, "CY": 28,
        "CZ": 24, "DE": 22, "DK": 18, "DO": 28, "EE": 20, "EG": 29, "ES": 24,
        "FI": 18, "FO": 18, "FR": 27, "GB": 22, "GE": 22, "GI": 23, "GL": 18,
        "GR": 27, "GT": 28, "HR": 21, "HU": 28, "IE": 22, "IL": 23, "IS": 26,
        "IT": 27, "JO": 30, "KW": 30, "KZ": 20, "LB": 28, "LC": 32, "LI": 21,
        "LT": 20, "LU": 20, "LV": 21, "MC": 27, "MD": 24, "ME": 22, "MK": 19,
        "MR": 27, "MT": 31, "MU": 30, "NL": 18, "NO": 15, "PK": 24, "PL": 28,
        "PS": 29, "PT": 25, "QA": 29, "RO": 24, "RS": 22, "SA": 24, "SE": 24,
        "SI": 19, "SK": 24, "SM": 27, "TN": 24, "TR": 26, "UA": 29, "VA": 22,
        "VG": 24, "XK": 20
    ]
    
    static func validateLength(_ iban: String) -> Bool {
        let cleaned = iban.replacingOccurrences(of: " ", with: "").uppercased()
        guard cleaned.count >= 2 else { return false }
        
        let countryCode = String(cleaned.prefix(2))
        
        if let expectedLength = ibanLengths[countryCode] {
            return cleaned.count == expectedLength
        }
        
        // Unknown country code, just check general length requirements
        return cleaned.count >= 15 && cleaned.count <= 34
    }
}
