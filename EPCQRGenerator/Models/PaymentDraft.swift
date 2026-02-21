//
//  PaymentDraft.swift
//  EPCQRGenerator
//
//  Created by Claude
//

import Foundation

struct DraftFolder: Identifiable, Codable {
    var id = UUID()
    var name: String
    var createdAt = Date()
}

struct PaymentDraft: Identifiable, Codable {
    var id = UUID()
    var name: String // User-friendly name for the draft
    var folderId: UUID? = nil // nil = unfiled (root level)
    var createdAt = Date()
    var updatedAt = Date()

    // EPC QR Code fields
    var serviceTag: String = "BCD" // Always BCD
    var version: String = "002" // Version 002
    var characterSet: String = "1" // 1 = UTF-8
    var identification: String = "SCT" // SEPA Credit Transfer

    var bic: String = "" // Optional
    var beneficiaryName: String = ""
    var beneficiaryIBAN: String = ""
    var amount: String = "" // EUR with decimal point, max 12 chars
    var purpose: String = "" // Optional, max 4 chars
    var structuredReference: String = "" // Optional, ISO 11649 RF Creditor Reference
    var unstructuredRemittance: String = "" // Max 140 chars
    var information: String = "" // Beneficiary to originator information, max 70 chars

    init(name: String = "New Payment") {
        self.name = name
    }
}

extension PaymentDraft {
    var isValid: Bool {
        return !beneficiaryName.isEmpty &&
               !beneficiaryIBAN.isEmpty &&
               IBANValidator.validate(beneficiaryIBAN)
    }

    var hasAmount: Bool {
        return !amount.isEmpty && Double(amount.replacingOccurrences(of: ",", with: ".")) ?? 0 > 0
    }
}
