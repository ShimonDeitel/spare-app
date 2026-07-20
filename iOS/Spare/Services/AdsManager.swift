import SwiftUI

/// Ad layer. Real network (AdMob) requires the GoogleMobileAds SDK + an
/// AdMob account, which needs an owner login — so v1 ships with a
/// self-promo house-ad banner (cross-promotes the portfolio, fully
/// App-Store-legal) shown only to free-tier users. Swapping in AdMob later
/// means replacing `HouseBannerView` with a `GADBannerView` wrapper; the
/// `adsEnabled` gate and placement stay the same.
enum AdsManager {
    static func adsEnabled(isPro: Bool) -> Bool { !isPro }
}

/// House banner shown at the top of the item list for free users.
struct HouseBannerView: View {
    var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 8)
                .fill(SPColor.sand.opacity(0.35))
                .frame(width: 40, height: 40)
                .overlay(Image(systemName: "mappin.and.ellipse").foregroundStyle(SPColor.clay))
            VStack(alignment: .leading, spacing: 2) {
                Text("Ad").font(SPFont.body(11)).foregroundStyle(SPColor.ink.opacity(0.5))
                Text("Remove ads with Spare Pro").font(SPFont.heading(14)).foregroundStyle(SPColor.ink)
            }
            Spacer()
        }
        .padding(12)
        .background(SPColor.mist)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .padding(.horizontal, 16)
    }
}
