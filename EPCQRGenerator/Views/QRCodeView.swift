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
    @State private var compositeImage: UIImage?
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
                ShareSheet(items: [compositeImage ?? qrCodeImage].compactMap { $0 })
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
            if let qrImage = qrCodeImage {
                renderCompositeImage(qrImage: qrImage)
            }
        }
    }

    private func renderCompositeImage(qrImage: UIImage) {
        if #available(iOS 16.0, *) {
            let card = QRCodeExportCard(qrImage: qrImage, draft: draft)
            let renderer = ImageRenderer(content: card)
            renderer.scale = 2.0
            compositeImage = renderer.uiImage
        } else {
            compositeImage = qrImage
        }
    }

    private func copyEPCStringToClipboard() {
        let epcString = EPCQRCodeGenerator.createEPCString(from: draft)
        UIPasteboard.general.string = epcString
        showingCopiedAlert = true
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}

// MARK: - Export Card (rendered into the shareable image)

@available(iOS 16.0, *)
struct QRCodeExportCard: View {
    let qrImage: UIImage
    let draft: PaymentDraft

    private let blue = Color(red: 0/255, green: 102/255, blue: 204/255)

    var body: some View {
        VStack(spacing: 0) {

            // Blue header
            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Image(systemName: "qrcode")
                        .font(.system(size: 18, weight: .semibold))
                    Text(NSLocalizedString("img.header.title", comment: ""))
                        .font(.system(size: 20, weight: .bold))
                }
                Text(NSLocalizedString("img.header.subtitle", comment: ""))
                    .font(.system(size: 13))
                    .opacity(0.85)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(blue)

            // QR code on light gray background
            VStack(spacing: 10) {
                Image(uiImage: qrImage)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 240, height: 240)
                    .padding(12)
                    .background(Color.white)
                    .cornerRadius(8)

                Text(NSLocalizedString("qr.scan_hint", comment: ""))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color(red: 0.45, green: 0.45, blue: 0.5))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(Color(red: 0.95, green: 0.95, blue: 0.97))

            // Payment details rows
            VStack(spacing: 0) {
                exportRow(label: NSLocalizedString("qr.label.recipient", comment: ""),
                          value: draft.beneficiaryName,
                          icon: "person")

                Divider().padding(.leading, 52)

                exportRow(label: NSLocalizedString("qr.label.iban", comment: ""),
                          value: IBANValidator.format(draft.beneficiaryIBAN),
                          icon: "creditcard")

                if draft.hasAmount {
                    Divider().padding(.leading, 52)
                    exportRow(
                        label: NSLocalizedString("qr.label.amount", comment: ""),
                        value: String(format: NSLocalizedString("qr.amount_format", comment: ""), draft.amount),
                        icon: "eurosign.circle"
                    )
                }

                if !draft.unstructuredRemittance.isEmpty {
                    Divider().padding(.leading, 52)
                    exportRow(label: NSLocalizedString("qr.label.reference", comment: ""),
                              value: draft.unstructuredRemittance,
                              icon: "text.alignleft")
                }

                if !draft.bic.isEmpty {
                    Divider().padding(.leading, 52)
                    exportRow(label: NSLocalizedString("qr.label.bic", comment: ""),
                              value: draft.bic,
                              icon: "building.columns")
                }
            }
            .background(Color.white)

            // Footer
            Text(NSLocalizedString("img.footer", comment: ""))
                .font(.system(size: 11))
                .foregroundColor(Color(red: 0.65, green: 0.65, blue: 0.65))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color(red: 0.97, green: 0.97, blue: 0.97))
        }
        .frame(width: 400)
        .background(Color.white)
    }

    private func exportRow(label: String, value: String, icon: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(blue)
                .frame(width: 20)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.5))
                Text(value)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color(red: 0.1, green: 0.1, blue: 0.1))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 13)
    }
}

// MARK: - Detail Row (in-app display only)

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

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct QRCodeView_Previews: PreviewProvider {
    static var previews: some View {
        QRCodeView(draft: PaymentDraft(name: "Test"))
    }
}
