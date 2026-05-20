import SwiftUI

struct TaskViewer: View {
    
    @EnvironmentObject var store: TaskStore
    @Environment(\.dismiss) var dismiss
    
    var task: Task
    var date: Date
    var allowCompletion: Bool = true
    
    
    // MARK: view
    
    var body: some View {
        
        VStack {
            
            header
            
            taskCard
            
            Spacer()
        }
        .background(Color(.systemGroupedBackground))
    }
    
    
    // MARK: header
    
    var header: some View {
        
        HStack {
            
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .padding(10)
                    .background(.gray.opacity(0.15))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            Text(task.name)
                .font(.headline)
            
            Spacer()
            
            Spacer().frame(width: 40)
        }
        .padding(.horizontal)
        .padding(.top)
    }
    
    
    // MARK: task card
    
    var taskCard: some View {
        
        VStack {
            
            Text(task.notes ?? "No description provided.")
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
            
            if allowCompletion {
                
                Divider()
                
                Toggle(
                    "Completed",
                    isOn: Binding(
                        get: {
                            store.isCompleted(taskID: task.id, date: date)
                        },
                        set: { _ in
                            store.toggleCompletion(taskID: task.id, date: date)
                        }
                    )
                )
            }
        }
        .padding()
        .background(.gray.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
        .padding(.top)
    }
}
