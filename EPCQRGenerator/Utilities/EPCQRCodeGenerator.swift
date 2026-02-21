//
//  EPCQRCodeGenerator.swift
//  EPCQRGenerator
//
//  Created by Claude
//

import Foundation
import UIKit
import CoreImage

struct EPCQRCodeGenerator {
    static func generateQRCode(from draft: PaymentDraft) -> UIImage? {
        let epcString = createEPCString(from: draft)
        return generateQRCodeImage(from: epcString)
    }
    
    static func createEPCString(from draft: PaymentDraft) -> String {
        var lines: [String] = []
        
        // Line 1: Service Tag (always BCD)
        lines.append(draft.serviceTag)
        
        // Line 2: Version (002)
        lines.append(draft.version)
        
        // Line 3: Character Set (1 = UTF-8)
        lines.append(draft.characterSet)
        
        // Line 4: Identification (SCT for SEPA Credit Transfer)
        lines.append(draft.identification)
        
        // Line 5: BIC (optional, can be empty)
        lines.append(draft.bic)
        
        // Line 6: Beneficiary Name (max 70 chars)
        lines.append(String(draft.beneficiaryName.prefix(70)))
        
        // Line 7: Beneficiary IBAN
        let cleanedIBAN = draft.beneficiaryIBAN.replacingOccurrences(of: " ", with: "")
        lines.append(cleanedIBAN)
        
        // Line 8: Amount in EUR (format: EUR123.45, max 12 chars including EUR)
        if !draft.amount.isEmpty {
            let amountValue = draft.amount.replacingOccurrences(of: ",", with: ".")
            // Format with proper decimal places
            if let doubleAmount = Double(amountValue) {
                let formattedAmount = String(format: "EUR%.2f", doubleAmount)
                lines.append(String(formattedAmount.prefix(12)))
            } else {
                lines.append("")
            }
        } else {
            lines.append("")
        }
        
        // Line 9: Purpose (optional, max 4 chars)
        lines.append(String(draft.purpose.prefix(4)))
        
        // Line 10: Structured Reference (optional, ISO 11649 RF reference)
        lines.append(String(draft.structuredReference.prefix(35)))
        
        // Line 11: Unstructured Remittance (max 140 chars)
        lines.append(String(draft.unstructuredRemittance.prefix(140)))
        
        // Line 12: Beneficiary to Originator Information (optional, max 70 chars)
        lines.append(String(draft.information.prefix(70)))
        
        return lines.joined(separator: "\n")
    }
    
    static func generateQRCodeImage(from string: String) -> UIImage? {
        let data = string.data(using: .utf8)
        
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else {
            return nil
        }
        
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("H", forKey: "inputCorrectionLevel") // High error correction
        
        guard let ciImage = filter.outputImage else {
            return nil
        }
        
        // Scale up the QR code for better quality
        let scale = UIScreen.main.scale * 5
        let transform = CGAffineTransform(scaleX: scale, y: scale)
        let scaledImage = ciImage.transformed(by: transform)
        
        let context = CIContext()
        guard let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage)
    }
    
    static func validateDraft(_ draft: PaymentDraft) -> [String] {
        var errors: [String] = []
        
        if draft.beneficiaryName.isEmpty {
            errors.append("Beneficiary name is required")
        }
        
        if draft.beneficiaryIBAN.isEmpty {
            errors.append("IBAN is required")
        } else if !IBANValidator.validate(draft.beneficiaryIBAN) {
            errors.append("IBAN is invalid")
        }
        
        if !draft.amount.isEmpty {
            let amountValue = draft.amount.replacingOccurrences(of: ",", with: ".")
            if let doubleAmount = Double(amountValue) {
                if doubleAmount <= 0 {
                    errors.append("Amount must be greater than zero")
                }
                if doubleAmount > 999999999.99 {
                    errors.append("Amount is too large")
                }
            } else {
                errors.append("Amount is invalid")
            }
        }
        
        if draft.beneficiaryName.count > 70 {
            errors.append("Beneficiary name is too long (max 70 characters)")
        }
        
        if draft.purpose.count > 4 {
            errors.append("Purpose code is too long (max 4 characters)")
        }
        
        if draft.unstructuredRemittance.count > 140 {
            errors.append("Remittance information is too long (max 140 characters)")
        }
        
        if draft.information.count > 70 {
            errors.append("Beneficiary information is too long (max 70 characters)")
        }
        
        return errors
    }
}
