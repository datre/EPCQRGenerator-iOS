//
//  EPCQRCodeGenerator.swift
//  EPCQRGenerator
//
//  Created by Claude
//

import Foundation
import UIKit
import CoreImage
import Vision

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
    
    // MARK: - QR Decoding

    /// Decode the payload string from a QR code contained in a UIImage.
    /// Uses the Vision framework — no external dependencies required.
    static func decodeQRFromImage(_ image: UIImage) -> String? {
        guard let cgImage = image.cgImage else { return nil }
        var decoded: String?
        let request = VNDetectBarcodesRequest { request, _ in
            decoded = (request.results as? [VNBarcodeObservation])?
                .first(where: { $0.symbology == .qr })?
                .payloadStringValue
        }
        request.symbologies = [.qr]
        try? VNImageRequestHandler(cgImage: cgImage, options: [:]).perform([request])
        return decoded
    }

    /// Parse a 12-line EPC/SEPA string back into a PaymentDraft.
    /// Returns nil if the string is not a valid EPC QR payload.
    static func parseEPCString(_ epcString: String) -> PaymentDraft? {
        let lines = epcString.components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: CharacterSet(charactersIn: "\r")) }
        guard lines.count >= 7,
              lines[0] == "BCD",
              lines.count > 3,
              lines[3] == "SCT" else { return nil }

        var draft = PaymentDraft()
        draft.bic                    = lines.count > 4  ? lines[4]  : ""
        draft.beneficiaryName        = lines.count > 5  ? lines[5]  : ""
        draft.beneficiaryIBAN        = lines.count > 6  ? lines[6]  : ""
        let rawAmount                = lines.count > 7  ? lines[7]  : ""
        draft.amount                 = rawAmount.hasPrefix("EUR") ? String(rawAmount.dropFirst(3)) : ""
        draft.purpose                = lines.count > 8  ? lines[8]  : ""
        draft.structuredReference    = lines.count > 9  ? lines[9]  : ""
        draft.unstructuredRemittance = lines.count > 10 ? lines[10] : ""
        draft.information            = lines.count > 11 ? lines[11] : ""
        return draft
    }

    // MARK: - Validation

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
