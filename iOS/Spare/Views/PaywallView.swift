import SwiftUI

struct PaywallView: View {
    @EnvironmentObject private var entitlements: EntitlementsStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                SPColor.linen.ignoresSafeArea()
                VStack(spacing: 22) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: 56))
                        .foregroundStyle(SPColor.teal)
                        .padding(.top, 12)

                    Text("Spare Pro")
                        .font(SPFont.title(26))
                        .foregroundStyle(SPColor.ink)

                    VStack(alignment: .leading, spacing: 14) {
                        featureRow(icon: "shippingbox.fill", text: "Unlimited tracked items")
                        featureRow(icon: "clock.arrow.circlepath", text: "Full location history per item")
                        featureRow(icon: "arrow.up.arrow.down", text: "\"Recently moved\" smart sort")
                    }
                    .padding()
                    .background(SPColor.mist, in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                    Spacer()

                    Button {
                        Task {
                            let success = await entitlements.purchase()
                            if success { dismiss() }
                        }
                    } label: {
                        Text(entitlements.purchaseInFlight ? "Processing..." : "Subscribe — \(entitlements.displayPrice)/month")
                    }
                    .buttonStyle(SPButtonStyle(background: SPColor.clay))
                    .disabled(entitlements.purchaseInFlight)

                    Text("Auto-renewable subscription, billed monthly to your Apple ID. Manage or cancel anytime in Settings.")
                        .font(SPFont.body(12))
                        .foregroundStyle(SPColor.ink.opacity(0.55))
                        .multilineTextAlignment(.center)

                    Button("Restore Purchases") {
                        Task { await entitlements.restore() }
                    }
                    .font(SPFont.body(14))
                    .foregroundStyle(SPColor.teal)
                }
                .padding()
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func featureRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(SPColor.sage)
                .frame(width: 24)
            Text(text)
                .font(SPFont.body(15))
                .foregroundStyle(SPColor.ink)
        }
    }
}
