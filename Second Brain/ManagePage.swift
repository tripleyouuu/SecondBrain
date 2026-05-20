import SwiftUI

struct ManagePage: View {
    
    @EnvironmentObject var store: TaskStore
    
    @State private var showAdd = false
    @State private var editTask: Task?
    
    
    // MARK: view
    
    var body: some View {
        
        VStack {
            
            header
            
            taskList
        }
        .background(Color(.systemGroupedBackground))
        
        .sheet(isPresented: $showAdd) {
            TaskEditor()
                .environmentObject(store)
        }
        
        .sheet(item: $editTask) {
            TaskEditor(editTask: $0)
                .environmentObject(store)
        }
    }
    
    
    // MARK: header
    
    var header: some View {
        
        HStack {
            
            Text("Second Brain")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Spacer()
            
            Button {
                showAdd = true
            } label: {
                
                Image(systemName: "plus")
                    .font(.title2)
                    .padding(10)
                    .background(Color(.systemBackground))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal)
    }
    
    
    // MARK: task list
    
    var taskList: some View {
        
        List {
            
            ForEach(store.tasks) { task in
                
                HStack {
                    
                    VStack(alignment: .leading) {
                        
                        Text(task.name)
                        
                        Text(task.repeatDays.count == 7 ? "Daily" : "Weekly")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundStyle(.tertiary)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    editTask = task
                }
                .listRowBackground(Color(.systemBackground))
            }
            .onDelete {
                store.tasks.remove(atOffsets: $0)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
    }
}
