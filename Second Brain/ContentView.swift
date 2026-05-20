import SwiftUI

struct ContentView: View {
    
    @StateObject var store = TaskStore()
    @State private var tabIndex = 0
    
    var body: some View {
        
        TabView(selection: $tabIndex) {
            
            TodayPage()
                .environmentObject(store)
                .tabItem {
                    Label("Today", systemImage: "list.dash")
                }
                .tag(0)
            
            
            NextPage()
                .environmentObject(store)
                .tabItem {
                    Label("Next", systemImage: "chevron.forward.2")
                }
                .tag(1)
            
            
            ManagePage()
                .environmentObject(store)
                .tabItem {
                    Label("Manage", systemImage: "square.and.pencil")
                }
                .tag(2)
        }
        .gesture(
            DragGesture()
                .onEnded { value in
                    
                    // swipe left for next tab
                    
                    if value.translation.width < -50 && tabIndex < 2 {
                        withAnimation(.easeInOut){
                            tabIndex += 1
                        }
                    }
                    
                    // swipe right for previous tab
                    
                    if value.translation.width > 50 && tabIndex > 0 {
                        withAnimation(.easeInOut){
                            tabIndex -= 1
                        }
                    }
                }
        )
    }
}
