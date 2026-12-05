import SwiftUI

struct SongCard: View {
    
    let entry: Song
    
    var body: some View {
        ZStack {
            VStack(spacing: 5) {
                // Album image: use remote URL if available, otherwise local asset
                if let urlStr = entry.imageURL, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        case .failure:
                            imagePlaceholder
                        case .empty:
                            ProgressView()
                                .frame(width: 192, height: 192)
                        @unknown default:
                            imagePlaceholder
                        }
                    }
                    .frame(width: 192, height: 192)
                    .clipShape(Circle())
                    .padding(.bottom)
                } else {
                    Image(entry.imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .font(.system(size: 100))
                        .frame(width: 192, height: 192, alignment: .center)
                        .clipShape(Circle())
                        .padding(.bottom)
                        .scaledToFill()
                }
                
                Text(entry.title)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                
                Text(entry.artist)
                    .font(.system(size: 14))
                    .foregroundStyle(Color(red: 0.5294117647058824, green: 0.6, blue: 0.9372549019607843))
                    .padding(.bottom, 20)
                    .lineLimit(1)
                
                NavigationLink("SEE DETAILS") {
                    SongDetailView(entry: entry)
                        .studioNavbar()
                }
                .padding()
                .frame(maxWidth: .infinity)
                .foregroundStyle(.white)
                .fontWeight(.bold)
                .studioGlass(regular: true, interactive: true)
                .background(Color(red: 0.050980392156862744, green: 0, blue: 0.3137254901960784)
                .clipShape(RoundedRectangle(cornerRadius: 32)))
                .overlay(
                    RoundedRectangle(cornerRadius: 32)
                        .stroke(Color.white, lineWidth: 0.5)
                )
                .padding(.leading)
                .padding(.trailing)
            }
            .frame(width: 280, height: 373)
            .studioGlass(in: RoundedRectangle(cornerRadius: 32))
            .background(LinearGradient(colors: [
                    Color("blue-ribbon-800"),
                    Color("blue-ribbon-900")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                    )
                .opacity(0.1)
                .clipShape(RoundedRectangle(cornerRadius: 32)))
        }
    }
    
    private var imagePlaceholder: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.15, green: 0.12, blue: 0.25))
            Image(systemName: "music.note")
                .font(.system(size: 50))
                .foregroundStyle(.white.opacity(0.4))
        }
        .frame(width: 192, height: 192)
    }
}

#Preview {
    SongCard(entry: Song(imageName: "laufey", title: "Promise", artist: "Laufey", emotion: ["Happy", "Sad"], emotionIcon: ["face.smiling", "drop.fill"]))
}
