import SwiftUI

struct ToolbarSquircle: View {
    let systemImage: String

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(Color.packerText)
            .frame(width: 44, height: 44)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.packerSand)
            )
    }
}

#Preview {
    HStack(spacing: 12) {
        ToolbarSquircle(systemImage: "chevron.left")
        ToolbarSquircle(systemImage: "star")
        ToolbarSquircle(systemImage: "ellipsis")
    }
    .padding()
    .background(Color.packerBackground)
}
