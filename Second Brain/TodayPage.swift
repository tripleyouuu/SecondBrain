import SwiftUI

struct TodayPage: View {
    
    @EnvironmentObject var store: TaskStore
    @State private var selectedInstance: TaskInstance?
    
    struct TaskInstance: Identifiable {
        let id = UUID()
        let task: Task
        let date: Date
    }
    
    
    // MARK: view
    
    var body: some View {
        
        let now = Date()
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: now)
        
        let dailies = store.tasks.filter { $0.repeatDays.count == 7 }
        let todays = store.tasks.filter { $0.repeatDays.contains(weekday) && $0.repeatDays.count < 7 }
        let pending = store.pendingInstances()
        
        VStack {
            
            header
            
            if pending.isEmpty && dailies.isEmpty && todays.isEmpty {
                
                Spacer()
                
                Text("Nothing of note. What's going on?")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
            } else {
                
                List {
                    
                    if !dailies.isEmpty {
                        
                        Section {
                            
                            ForEach(dailies) { task in
                                
                                row(
                                    title: task.name,
                                    completed: store.isCompleted(taskID: task.id, date: now)
                                )
                                .onTapGesture {
                                    selectedInstance = TaskInstance(task: task, date: now)
                                }
                                .listRowBackground(Color(.systemBackground))
                            }
                            
                        } header: {
                            Text("DAILIES")
                                .foregroundStyle(.blue)
                        }
                    }
                    
                    
                    if !todays.isEmpty {
                        
                        Section {
                            
                            ForEach(todays) { task in
                                
                                row(
                                    title: task.name,
                                    completed: store.isCompleted(taskID: task.id, date: now)
                                )
                                .onTapGesture {
                                    selectedInstance = TaskInstance(task: task, date: now)
                                }
                                .listRowBackground(Color(.systemBackground))
                            }
                            
                        } header: {
                            Text((weekdayName(now) + "S").uppercased())
                                .foregroundStyle(.blue)
                        }
                    }
                    
                    
                    if !pending.isEmpty {
                        
                        Section {
                            
                            ForEach(pending, id: \.date) { item in
                                
                                pendingRow(
                                    title: item.task.name,
                                    day: weekdayName(item.date),
                                    completed: store.isCompleted(taskID: item.task.id, date: item.date)
                                )
                                .onTapGesture {
                                    selectedInstance = TaskInstance(task: item.task, date: item.date)
                                }
                                .listRowBackground(Color(.systemBackground))
                            }
                            
                        } header: {
                            Text("PENDING")
                                .foregroundStyle(.blue)
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
                .background(Color(.systemGroupedBackground))
            }
        }
        .background(Color(.systemGroupedBackground))
        .sheet(item: $selectedInstance) {
            TaskViewer(
                task: $0.task,
                date: $0.date,
                allowCompletion: true
            )
            .environmentObject(store)
        }
    }
    
    
    // MARK: header
    
    var header: some View {
        
        let now = Date()
        
        let topFormatter: DateFormatter = {
            let f = DateFormatter()
            f.dateFormat = "d MMMM YYYY"
            return f
        }()
        
        let dayFormatter: DateFormatter = {
            let f = DateFormatter()
            f.dateFormat = "EEEE"
            return f
        }()
        
        return VStack {
            
            Text(topFormatter.string(from: now))
            
            Text(dayFormatter.string(from: now))
                .font(.largeTitle)
                .fontWeight(.semibold)
        }
        .padding(.top)
    }
    
    
    // MARK: rows
    
    func row(title: String, completed: Bool) -> some View {
        
        HStack {
            
            Text(title)
            
            Spacer()
            
            if completed {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                Image(systemName: "chevron.right")
                    .foregroundStyle(.tertiary)
            }
        }
    }
    
    
    func pendingRow(title: String, day: String, completed: Bool) -> some View {
        
        HStack {
            
            Text(title)
            
            Spacer()
            
            if completed {
                
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                
            } else {
                
                Text(day)
                    .foregroundStyle(.tertiary)
                
                Image(systemName: "chevron.right")
                    .foregroundStyle(.tertiary)
            }
        }
    }
    
    
    // MARK: helpers
    
    func weekdayName(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "EEEE"
        return f.string(from: date)
    }
}
