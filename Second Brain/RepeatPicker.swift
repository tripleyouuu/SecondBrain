import SwiftUI

struct RepeatPicker: View {
    
    @Binding var selectedDays: Set<Int>
    
    @Environment(\.dismiss) var dismiss
    
    
    // MARK: weekday list
    
    let days = [
        (2, "Monday"),
        (3, "Tuesday"),
        (4, "Wednesday"),
        (5, "Thursday"),
        (6, "Friday"),
        (7, "Saturday"),
        (1, "Sunday")
    ]
    
    
    // MARK: view
    
    var body: some View {
        
        NavigationStack {
            
            List {
                
                ForEach(days, id: \.0) { day in
                    
                    HStack {
                        
                        Text(day.1)
                        
                        Spacer()
                        
                        if selectedDays.contains(day.0) {
                            Image(systemName: "checkmark")
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        toggle(day.0)
                    }
                }
            }
            .navigationTitle("Repeat")
            .toolbar {
                
                ToolbarItem(placement: .topBarLeading) {
                    
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                }
            }
        }
    }
    
    
    // MARK: logic
    
    func toggle(_ day: Int) {
        
        if selectedDays.contains(day) {
            selectedDays.remove(day)
        } else {
            selectedDays.insert(day)
        }
    }
}
