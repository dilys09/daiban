import SwiftUI

/// 用已定稿的平面「糯糯」形象，保持 Chiikawa 式扁圆麻薯，不引用官方角色。
struct NuonuoView: View {
    var size: CGFloat = 44

    var body: some View {
        Image("Nuonuo")
            .resizable()
            .interpolation(.high)
            .scaledToFit()
            .frame(height: size)
            .accessibilityHidden(true)
    }
}

#Preview {
    NuonuoView(size: 80)
        .padding()
        .background(Theme.cream)
}
