import Foundation
import Combine

class TaskStore: ObservableObject {
    
    // MARK: stored data
    
    @Published var tasks: [Task] = [] {
        didSet { saveTasks() }
    }
    
    private let fileURL: URL
    
    
    // MARK: init
    
    init() {
        
        let documents = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
        
        fileURL = documents.appendingPathComponent("tasks.json")
        
        loadTasks()
    }
    
    
    // MARK: date helpers
    
    func dateKey(_ date: Date) -> String {
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        return formatter.string(from: date)
    }
    
    
    func todayKey() -> String {
        dateKey(Date())
    }
    
    
    // MARK: completion logic
    
    func toggleCompletion(taskID: UUID, date: Date) {
        
        guard let index = tasks.firstIndex(where: { $0.id == taskID }) else { return }
        
        let key = dateKey(date)
        
        tasks[index].completionHistory[key] =
            !(tasks[index].completionHistory[key] ?? false)
    }
    
    
    func isCompleted(taskID: UUID, date: Date) -> Bool {
        
        guard let task = tasks.first(where: { $0.id == taskID }) else {
            return false
        }
        
        return task.completionHistory[dateKey(date)] == true
    }
    
    
    // MARK: pending logic
    
    func pendingInstances() -> [(task: Task, date: Date)] {
        
        var result: [(Task, Date)] = []
        
        let calendar = Calendar.current
        let today = Date()
        
        for task in tasks {
            
            // ignore daily tasks
            
            if task.repeatDays.count == 7 { continue }
            
            
            for offset in 1...7 {
                
                guard let date = calendar.date(
                    byAdding: .day,
                    value: -offset,
                    to: today
                ) else { continue }
                
                
                // ignore dates before the task existed
                
                if calendar.startOfDay(for: date) < calendar.startOfDay(for: task.createdAt) {
                    continue
                }
                
                
                let weekday = calendar.component(.weekday, from: date)
                
                
                if task.repeatDays.contains(weekday) &&
                    !isCompleted(taskID: task.id, date: date) {
                    
                    result.append((task, date))
                }
            }
        }
        
        return result
    }
    
    
    // MARK: persistence
    
    private func saveTasks() {
        
        do {
            
            let data = try JSONEncoder().encode(tasks)
            
            try data.write(
                to: fileURL,
                options: [.atomicWrite]
            )
            
        } catch {
            
            print("Failed to save tasks:", error)
        }
    }
    
    
    private func loadTasks() {
        
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        
        do {
            
            let data = try Data(contentsOf: fileURL)
            
            tasks = try JSONDecoder().decode([Task].self, from: data)
            
        } catch {
            
            print("Failed to load tasks:", error)
        }
    }
}
