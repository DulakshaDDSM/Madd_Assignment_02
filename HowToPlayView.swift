import SwiftUI

struct HowToPlayView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            RadialGradient(colors: [Color.black, Color.purple.opacity(0.25), Color.black], center: .center, startRadius: 10, endRadius: 1000)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 28) {
                Text("How to Play")
                    .font(.system(size: 64, weight: .heavy, design: .rounded))
                    .foregroundStyle(LinearGradient(colors: [.purple, .pink], startPoint: .leading, endPoint: .trailing))
                    .shadow(color: .pink.opacity(0.6), radius: 18, x: 0, y: 0)

                Text("Match the number! Toggle the binary tiles (powers of two) so their sum equals the target decimal. Select to add, deselect to subtract. When the totals match, you win.")
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.9))

                Spacer()

                Button {
                    dismiss()
                } label: {
                    Text("Back")
                        .font(.system(size: 28, weight: .semibold, design: .rounded))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color.green.opacity(0.25))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(LinearGradient(colors: [.green, .mint], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .shadow(color: .green.opacity(0.6), radius: 10, x: 0, y: 0)
                }
                .focusable(true)
            }
            .padding(40)
        }
    }
}
