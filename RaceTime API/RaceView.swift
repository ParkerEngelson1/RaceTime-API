import SwiftUI

struct RaceView: View {
    @State var showingAlert = false
    @State private var sessions = [Session]()
    let track: String
    var body: some View {
        List { // Used list & ForEach loop to prevent picture appearing in each list box.
            ForEach(sessions) { session in
                HStack {
                    Text(session.session_name)
                        .font(.headline)
                    Spacer()
                    Text(formatDate(session.date_start))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }
            Spacer()
            Image(track)  // Used ChatGPT to help me format the picture, prompt: "Help me format a picture of the race track under my list.
                .resizable()
                .scaledToFit()
                .frame(height: 180)
                .cornerRadius(12)
                .padding(.horizontal)
                .padding(.vertical, 8)
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)
        }
        .navigationTitle("Sessions at " + track)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await getSessions()
        }
        .alert(isPresented: $showingAlert) {
            Alert(title: Text("Loading Error"),
                  message: Text("There was a problem loading the race data"),
                  dismissButton: .default(Text("OK")))
        }
    }
    
    func getSessions() async {
        let query = "https://api.openf1.org/v1/sessions?year=2026"
        
        guard let url = URL(string: query) else {
            showingAlert = true
            return
        }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decodedResponse = try JSONDecoder().decode([Session].self, from: data)
            let filtered = decodedResponse
                .filter { $0.location == track } 
                .sorted { $0.date_start < $1.date_start }
            
            await MainActor.run {
                self.sessions = filtered
            }
        } catch {
            showingAlert = true
            print(error)
        }
    }
    
    func formatDate(_ isoDate: String) -> String { // ChatGPT Helper func for getting dates organized.
        let formatter = ISO8601DateFormatter()
        if let date = formatter.date(from: isoDate) {
            let display = DateFormatter()
            display.dateStyle = .medium
            display.timeStyle = .short
            return display.string(from: date)
        }
        return isoDate
    }
}

struct Session: Identifiable, Codable {
    let id = UUID()
    let location: String
    let session_name: String
    let date_start: String
    
    enum CodingKeys: String, CodingKey {
        case location
        case session_name
        case date_start
    }
}

#Preview {
    RaceView(track: "Bahrain") // Default
}
