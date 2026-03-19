import SwiftUI

struct ContentView: View {
    @State private var showingAlert = false
    @State private var tracks = [String]()
    var body: some View {
        NavigationView {
            List(tracks, id: \.self) { track in
                NavigationLink(destination: RaceView(track: track)) {
                    Text(track) // gets list of tracks
                }
            }
            .navigationTitle("F1 2026 RACES")
            .navigationBarTitleDisplayMode(.inline)
        }
        .task {
            await getTracks()
        }
        .alert(isPresented: $showingAlert) { // check for load
            Alert(title: Text("Loading Error"),
                  message: Text("There was a problem loading the data"),
                  dismissButton: .default(Text("OK")))
        }
    }
    
    func getTracks() async { // used chatGPT to help me sort races by date, not alphabetically
        let query = "https://api.openf1.org/v1/sessions?year=2026"
        if let url = URL(string: query) {
            if let (data, _) = try? await URLSession.shared.data(from: url) {
                if let decodedResponse = try? JSONDecoder().decode([Session].self, from: data) {
                    let raceTracks = decodedResponse
                        .filter { $0.session_name == "Race" }
                        .sorted { $0.date_start < $1.date_start }
                        .map { $0.location }
                    tracks = raceTracks
                    return
                }
            }
        }
        
        showingAlert = true
    }
}

#Preview {
    ContentView()
}
