//
//  QRCodeView.swift
//  EPCQRGenerator
//
//  Created by Claude
//

import SwiftUI

struct QRCodeView: View {
    @Environment(\.dismiss) var dismiss
    let draft: PaymentDraft
    @State private var qrCodeImage: UIImage?
    @State private var showingShareSheet = false
    @State private var showingCopiedAlert = false
    @State private var validationErrors: [String] = []
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    if validationErrors.isEmpty {
                        // QR Code Display
                        VStack(spacing: 16) {
                            if let qrCodeImage = qrCodeImage {
                                Image(uiImage: qrCodeImage)
                                    .interpolation(.none)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 280, height: 280)
                                    .background(Color.white)
                                    .cornerRadius(12)
                                    .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 4)
                                    .padding()
                            } else {
                                ProgressView()
                                    .frame(width: 280, height: 280)
                            }
                            
                            Text(NSLocalizedString("qr.scan_hint", comment: ""))
                                .font(.headline)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 32)
                        
                        // Payment Details
                        VStack(alignment: .leading, spacing: 16) {
                            Text(NSLocalizedString("qr.section.details", comment: ""))
                                .font(.headline)
                            
                            DetailRow(label: NSLocalizedString("qr.label.recipient", comment: ""), value: draft.beneficiaryName)
                            DetailRow(label: NSLocalizedString("qr.label.iban", comment: ""), value: IBANValidator.format(draft.beneficiaryIBAN))
                            
                            if draft.hasAmount {
                                DetailRow(
                                    label: NSLocalizedString("qr.label.amount", comment: ""),
                                    value: String(format: NSLocalizedString("qr.amount_format", comment: ""), draft.amount)
                                )
                            }
                            
                            if !draft.unstructuredRemittance.isEmpty {
                                DetailRow(label: NSLocalizedString("qr.label.reference", comment: ""), value: draft.unstructuredRemittance)
                            }
                            
                            if !draft.bic.isEmpty {
                                DetailRow(label: NSLocalizedString("qr.label.bic", comment: ""), value: draft.bic)
                            }
                        }
                        .padding()
                        .background(Color(UIColor.secondarySystemGroupedBackground))
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
                        .padding(.horizontal)
                        
                        // Action Buttons
                        VStack(spacing: 12) {
                            Button(action: {
                                showingShareSheet = true
                            }) {
                                HStack {
                                    Image(systemName: "square.and.arrow.up")
                                    Text(NSLocalizedString("qr.button.share", comment: ""))
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(red: 0/255, green: 102/255, blue: 204/255))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                            
                            Button(action: {
                                copyEPCStringToClipboard()
                            }) {
                                HStack {
                                    Image(systemName: "doc.on.doc")
                                    Text(NSLocalizedString("qr.button.copy_epc", comment: ""))
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(UIColor.tertiarySystemGroupedBackground))
                                .foregroundColor(Color(red: 0/255, green: 102/255, blue: 204/255))
                                .cornerRadius(12)
                            }
                        }
                        .padding(.horizontal)
                        
                    } else {
                        // Validation Errors
                        VStack(spacing: 16) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 60))
                                .foregroundColor(.orange)
                                .padding(.top, 32)
                            
                            Text(NSLocalizedString("qr.validation.title", comment: ""))
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(validationErrors, id: \.self) { error in
                                    HStack(alignment: .top) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.red)
                                        Text(error)
                                            .font(.body)
                                    }
                                }
                            }
                            .padding()
                            .background(Color(UIColor.tertiarySystemGroupedBackground))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                    }
                    
                    Spacer(minLength: 40)
                }
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle(NSLocalizedString("qr.title", comment: ""))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(NSLocalizedString("qr.button.done", comment: "")) {
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                if let qrCodeImage = qrCodeImage {
                    ShareSheet(items: [qrCodeImage])
                }
            }
            .alert(NSLocalizedString("qr.alert.copied.title", comment: ""), isPresented: $showingCopiedAlert) {
                Button(NSLocalizedString("advanced.info.ok", comment: "")) { }
            } message: {
                Text(NSLocalizedString("qr.alert.copied.message", comment: ""))
            }
        }
        .onAppear {
            generateQRCode()
        }
    }
    
    private func generateQRCode() {
        validationErrors = EPCQRCodeGenerator.validateDraft(draft)
        
        if validationErrors.isEmpty {
            qrCodeImage = EPCQRCodeGenerator.generateQRCode(from: draft)
        }
    }
    
    private func copyEPCStringToClipboard() {
        let epcString = EPCQRCodeGenerator.createEPCString(from: draft)
        UIPasteboard.general.string = epcString
        showingCopiedAlert = true
        
        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.body)
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct QRCodeView_Previews: PreviewProvider {
    static var previews: some View {
        QRCodeView(draft: PaymentDraft(name: "Test"))
    }
}
