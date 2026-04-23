import SwiftUI

struct SandActionButton: View {
    let title: String
    let systemImage: String
    let tint: Color
    let action: () -> Void

    init(
        _ title: String,
        systemImage: String,
        tint: Color = .packerText,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.tint = tint
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .semibold))
                Text(title)
                    .font(.packerBody)
                Spacer(minLength: 0)
            }
            .foregroundStyle(tint)
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.packerSand)
            )
        }
        .buttonStyle(.packerPress)
    }
}

#Preview {
    VStack(spacing: 12) {
        SandActionButton("Open Link", systemImage: "safari") {}
        SandActionButton("Delete Item", systemImage: "trash", tint: .red) {}
    }
    .padding()
    .background(Color.packerBackground)
}
