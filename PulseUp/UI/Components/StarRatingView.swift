import SwiftUI

struct StarRatingView: View {
    @Binding var rating: Int
    var maxRating: Int = 5
    var color: Color = .sleepColor
    var size: CGFloat = 28
    var isReadOnly: Bool = false

    var body: some View {
        HStack(spacing: Spacing.xs) {
            ForEach(1...maxRating, id: \.self) { index in
                Image(systemName: index <= rating ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(index <= rating ? color : Color.secondary.opacity(0.3))
                    .scaleEffect(index <= rating ? 1.0 : 0.9)
                    .animation(.spring(duration: 0.2), value: rating)
                    .onTapGesture {
                        guard !isReadOnly else { return }
                        withAnimation {
                            rating = index
                        }
                    }
            }
        }
    }
}

struct StarRatingReadOnly: View {
    let rating: Int
    var maxRating: Int = 5
    var color: Color = .sleepColor
    var size: CGFloat = 14

    var body: some View {
        StarRatingView(
            rating: .constant(rating),
            maxRating: maxRating,
            color: color,
            size: size,
            isReadOnly: true
        )
    }
}

private struct StarRatingPreviewWrapper: View {
    @State private var rating = 3

    var body: some View {
        VStack(spacing: Spacing.lg) {
            StarRatingView(rating: $rating, color: .sleepColor)
            StarRatingReadOnly(rating: 4)
        }
        .padding()
    }
}

#Preview {
    StarRatingPreviewWrapper()
}
