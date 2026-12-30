import SwiftUI

/// Square tile with a chord name and its diagram.
struct ChordCard: View {
    let chord: String
    let chordImage: String

    var body: some View {
        VStack(spacing: 6) {
            Text(chord)
                .font(.urbanist(17, .bold, relativeTo: .headline))
                .foregroundStyle(.white)
            Image(chordImage)
                .resizable()
                .scaledToFit()
                .frame(height: 34)
                .accessibilityHidden(true)
        }
        .padding(10)
        .frame(width: 80, height: 80)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color("blue-ribbon-800"))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color("blue-ribbon-600").opacity(0.6), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Chord \(chord)")
    }
}

#Preview {
    ChordCard(chord: "Am", chordImage: "chord")
        .padding()
        .background(Color.black)
}
