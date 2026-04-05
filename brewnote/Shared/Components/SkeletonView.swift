import SwiftUI

struct SkeletonRow: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 4)
                .fill(AppTheme.fill)
                .frame(width: 160, height: 16)
            RoundedRectangle(cornerRadius: 4)
                .fill(AppTheme.secondaryFill)
                .frame(width: 100, height: 12)
        }
        .padding(.vertical, 4)
        .modifier(ShimmerModifier())
    }
}

struct SkeletonListView: View {
    let count: Int

    var body: some View {
        ForEach(0..<count, id: \.self) { _ in
            SkeletonRow()
        }
    }
}

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = -200

    func body(content: Content) -> some View {
        content
            .overlay(
                LinearGradient(
                    gradient: Gradient(colors: [.clear, Color.white.opacity(0.15), .clear]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .offset(x: phase)
                .clipped()
            )
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    phase = 300
                }
            }
    }
}
