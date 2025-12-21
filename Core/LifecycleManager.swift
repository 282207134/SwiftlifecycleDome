//
//  LifecycleManager.swift
//  Swift生命周期组件化项目
//
//  生命周期管理器
//  负责协调和管理所有组件的生命周期执行
//

import Foundation

/// 生命周期管理器
/// 统一管理所有组件的生命周期执行，确保组件按正确的顺序初始化
class LifecycleManager: LifecycleEventHandler {
    
    // MARK: - 属性
    
    /// 已注册的组件字典（按阶段分组）
    private var components: [LifecyclePhase: [LifecycleComponent]] = [:]
    
    /// 已初始化的组件集合
    private var initializedComponents: Set<String> = []
    
    /// 生命周期执行状态
    private(set) var executionStatus: LifecycleExecutionStatus = .idle
    
    /// 生命周期开始时间
    private(set) var startTime: Date?
    
    /// 生命周期完成时间
    private(set) var completionTime: Date?
    
    /// 总执行时间
    var totalExecutionTime: TimeInterval {
        guard let start = startTime, let completion = completionTime else {
            return 0
        }
        return completion.timeIntervalSince(start)
    }
    
    // MARK: - 初始化
    
    /// 构造函数
    init() {
        print("🚀 生命周期管理器创建完成")
    }
    
    // MARK: - 组件注册
    
    /// 注册组件到生命周期管理器
    /// - Parameter component: 要注册的组件
    func registerComponent(_ component: LifecycleComponent) {
        let phase = component.lifecyclePhase
        
        if components[phase] == nil {
            components[phase] = []
        }
        
        // 检查组件是否已存在
        if !(components[phase]?.contains(where: { $0.componentIdentifier == component.componentIdentifier }) ?? false) {
            components[phase]?.append(component)
            print("📝 组件已注册: \(component.componentIdentifier) -> \(phase.chineseDescription)")
        } else {
            print("⚠️ 组件已存在: \(component.componentIdentifier)")
        }
    }
    
    /// 批量注册组件
    /// - Parameter components: 要注册的组件数组
    func registerComponents(_ componentsArray: [LifecycleComponent]) {
        for component in componentsArray {
            registerComponent(component)
        }
    }
    
    // MARK: - 生命周期执行
    
    /// 执行完整的生命周期
    /// - Returns: 执行是否成功
    @discardableResult
    func executeLifecycle() -> Bool {
        print("\n" + "="*80)
        print("🚀 开始执行应用生命周期")
        print("="*80)
        
        startTime = Date()
        executionStatus = .executing
        
        var totalSuccess = true
        
        // 按阶段执行（按执行顺序排序）
        let phases = LifecyclePhase.allCases.sorted { $0.executionOrder < $1.executionOrder }
        
        for phase in phases {
            onLifecyclePhaseStarted(phase)
            
            let phaseSuccess = executePhase(phase)
            if !phaseSuccess {
                totalSuccess = false
                print("❌ 阶段执行失败: \(phase.chineseDescription)")
                break
            }
            
            onLifecyclePhaseCompleted(phase)
        }
        
        completionTime = Date()
        executionStatus = totalSuccess ? .completed : .failed
        
        print("\n" + "="*80)
        if totalSuccess {
            print("🎉 应用生命周期执行成功!")
            print("⏱️ 总执行时间: \(String(format: "%.2f", totalExecutionTime)) 秒")
        } else {
            print("💥 应用生命周期执行失败!")
        }
        print("="*80 + "\n")
        
        return totalSuccess
    }
    
    /// 执行指定的生命周期阶段
    /// - Parameter phase: 要执行的阶段
    /// - Returns: 执行是否成功
    private func executePhase(_ phase: LifecyclePhase) -> Bool {
        print("\n📍 开始执行阶段: \(phase.chineseDescription)")
        
        guard let phaseComponents = components[phase], !phaseComponents.isEmpty else {
            print("ℹ️ 阶段 \(phase.chineseDescription) 没有注册组件，跳过执行")
            return true
        }
        
        // 按优先级排序（优先级高的先执行）
        let sortedComponents = phaseComponents.sorted { $0.priority > $1.priority }
        
        var phaseSuccess = true
        
        for component in sortedComponents {
            print("  🔧 正在初始化组件: \(component.componentIdentifier)")
            
            let componentSuccess = component.initialize()
            
            if componentSuccess {
                initializedComponents.insert(component.componentIdentifier)
            } else {
                phaseSuccess = false
                print("  ❌ 组件初始化失败: \(component.componentIdentifier)")
                break
            }
        }
        
        return phaseSuccess
    }
    
    // MARK: - LifecycleEventHandler 协议实现
    
    /// 处理生命周期开始事件
    /// - Parameter phase: 当前生命周期阶段
    func onLifecyclePhaseStarted(_ phase: LifecyclePhase) {
        print("\n🔔 生命周期阶段开始: \(phase.chineseDescription)")
        print("  📋 当前阶段包含组件数量: \(components[phase]?.count ?? 0)")
        
        // 输出组件列表
        if let phaseComponents = components[phase], !phaseComponents.isEmpty {
            print("  📦 阶段组件列表:")
            for component in phaseComponents.sorted(by: { $0.priority > $1.priority }) {
                print("    - \(component.componentIdentifier) (优先级: \(component.priority))")
            }
        }
    }
    
    /// 处理生命周期结束事件
    /// - Parameter phase: 当前生命周期阶段
    func onLifecyclePhaseCompleted(_ phase: LifecyclePhase) {
        let componentCount = components[phase]?.count ?? 0
        print("✅ 生命周期阶段完成: \(phase.chineseDescription) (\(componentCount) 个组件)")
    }
    
    /// 处理生命周期错误事件
    /// - Parameters:
    ///   - phase: 当前生命周期阶段
    ///   - error: 发生的错误
    func onLifecyclePhaseError(_ phase: LifecyclePhase, error: Error) {
        print("💥 生命周期阶段错误: \(phase.chineseDescription)")
        print("  错误信息: \(error.localizedDescription)")
    }
    
    // MARK: - 清理和查询方法
    
    /// 清理所有组件
    func cleanupAllComponents() {
        print("\n🧹 开始清理所有组件")
        
        for component in initializedComponents.compactMap { getComponent(byIdentifier: $0) } {
            component.cleanup()
        }
        
        initializedComponents.removeAll()
        components.removeAll()
        executionStatus = .idle
        
        print("🧽 所有组件清理完成")
    }
    
    /// 根据标识符获取组件
    /// - Parameter identifier: 组件标识符
    /// - Returns: 找到的组件，如果没有找到返回 nil
    private func getComponent(byIdentifier identifier: String) -> LifecycleComponent? {
        for phaseComponents in components.values {
            if let component = phaseComponents.first(where: { $0.componentIdentifier == identifier }) {
                return component
            }
        }
        return nil
    }
    
    /// 获取生命周期执行报告
    /// - Returns: 执行报告字符串
    func getExecutionReport() -> String {
        var report = "\n📊 生命周期执行报告\n"
        report += "=" * 50 + "\n"
        report += "执行状态: \(executionStatus.chineseDescription)\n"
        report += "开始时间: \(startTime?.description ?? "未开始")\n"
        report += "完成时间: \(completionTime?.description ?? "未完成")\n"
        report += "总执行时间: \(String(format: "%.2f", totalExecutionTime)) 秒\n"
        report += "已初始化组件数: \(initializedComponents.count)\n"
        
        report += "\n📋 按阶段统计:\n"
        for phase in LifecyclePhase.allCases.sorted(by: { $0.executionOrder < $1.executionOrder }) {
            let componentCount = components[phase]?.count ?? 0
            let initializedCount = components[phase]?.filter { initializedComponents.contains($0.componentIdentifier) }.count ?? 0
            report += "  \(phase.chineseDescription): \(initializedCount)/\(componentCount) 组件\n"
        }
        
        return report
    }
}

/// 生命周期执行状态枚举
enum LifecycleExecutionStatus {
    case idle
    case executing
    case completed
    case failed
    
    /// 获取状态的中文描述
    var chineseDescription: String {
        switch self {
        case .idle:
            return "空闲"
        case .executing:
            return "执行中"
        case .completed:
            return "已完成"
        case .failed:
            return "执行失败"
        }
    }
}