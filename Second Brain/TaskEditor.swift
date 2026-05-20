import SwiftUI

struct TaskEditor: View {
    
    @EnvironmentObject var store: TaskStore
    @Environment(\.dismiss) var dismiss
    
    var editTask: Task?
    
    @State private var name = ""
    @State private var notes = ""
    @State private var repeatDays: Set<Int> = []
    
    @State private var showRepeat = false
    
    
    // MARK: view
    
    var body: some View {
        
        NavigationStack {
            
            VStack(spacing: 20) {
                
                nameCard
                
                repeatCard
                
                if editTask != nil {
                    deleteButton
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle(editTask == nil ? "Add Task" : "Edit Task")
            .toolbar { toolbar }
            .sheet(isPresented: $showRepeat) {
                RepeatPicker(selectedDays: $repeatDays)
            }
        }
        .onAppear { loadExistingTask() }
    }
    
    
    // MARK: cards
    
    var nameCard: some View {
        
        VStack {
            
            TextField("Name", text: $name)
            
            Divider()
            
            TextEditor(text: $notes)
                .frame(maxHeight: 180)
                .scrollContentBackground(.hidden)
        }
        .padding()
        .background(.gray.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    
    var repeatCard: some View {
        
        Button {
            showRepeat = true
        } label: {
            
            HStack {
                
                Text("Repeat")
                    .foregroundStyle(.blue)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundStyle(.tertiary)
            }
            .padding()
            .background(.gray.opacity(0.15))
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
    
    
    var deleteButton: some View {
        
        Button("Delete Task") {
            
            if let editTask {
                store.tasks.removeAll { $0.id == editTask.id }
            }
            
            dismiss()
        }
        .foregroundStyle(.red)
    }
    
    
    // MARK: toolbar
    
    var toolbar: some ToolbarContent {
        
        Group {
            
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                }
            }
            
            
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    saveTask()
                } label: {
                    Image(systemName: "checkmark")
                }
                .disabled(name.isEmpty || repeatDays.isEmpty)
            }
        }
    }
    
    
    // MARK: logic
    
    func loadExistingTask() {
        
        guard let editTask else { return }
        
        name = editTask.name
        notes = editTask.notes ?? ""
        repeatDays = editTask.repeatDays
    }
    
    
    func saveTask() {
        
        let newTask = Task(
            id: editTask?.id ?? UUID(),
            name: name,
            notes: notes.isEmpty ? nil : notes,
            repeatDays: repeatDays,
            completionHistory: editTask?.completionHistory ?? [:],
            createdAt: editTask?.createdAt ?? Date()
        )
        
        if let editTask,
           let index = store.tasks.firstIndex(where: { $0.id == editTask.id }) {
            store.tasks[index] = newTask
        } else {
            store.tasks.append(newTask)
        }
        
        dismiss()
    }
}
