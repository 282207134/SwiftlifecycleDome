//
//  BaseComponent.swift
//  Swift生命周期组件化项目
//
//  组件基类
//  为所有功能组件提供基础功能和通用实现
//

import Foundation

/// 组件基类
/// 所有组件都应该继承此类，获得基本的生命周期管理功能
class BaseComponent: LifecycleComponent {
    
    // MARK: - 属性
    
    /// 组件的唯一标识符（子类必须重写）
    var componentIdentifier: String {
        return String(describing: type(of: self))
    }
    
    /// 组件的生命周期阶段（子类必须重写）
    var lifecyclePhase: LifecyclePhase {
        fatalError("子类必须实现 lifecyclePhase 属性")
    }
    
    /// 组件的优先级（数值越大优先级越高，默认值为0）
    var priority: Int {
        return 0
    }
    
    /// 组件的当前状态
    private(set) var status: ComponentStatus = .uninitialized
    
    /// 组件的初始化时间戳
    private(set) var initializationTime: Date?
    
    /// 组件的错误信息
    private(set) var lastError: Error?
    
    // MARK: - 初始化
    
    /// 构造函数
    init() {
        print("📦 组件创建: \(componentIdentifier)")
    }
    
    // MARK: - LifecycleComponent 协议实现
    
    /// 执行组件的初始化操作
    /// 子类应该重写此方法来实现具体的初始化逻辑
    /// - Returns: 初始化是否成功
    func initialize() -> Bool {
        print("🔧 开始初始化组件: \(componentIdentifier)")
        status = .initializing
        
        // 模拟初始化过程
        Thread.sleep(forTimeInterval: 0.1)
        
        let success = performInitialization()
        
        if success {
            status = .initialized
            initializationTime = Date()
            print("✅ 组件初始化成功: \(componentIdentifier)")
        } else {
            status = .failed(error: ComponentInitializationError.initializationFailed)
            print("❌ 组件初始化失败: \(componentIdentifier)")
        }
        
        return success
    }
    
    /// 执行具体的初始化逻辑（子类重写）
    /// - Returns: 初始化是否成功
    func performInitialization() -> Bool {
        // 默认实现：简单的初始化
        return true
    }
    
    /// 执行组件的清理操作
    func cleanup() {
        print("🧹 开始清理组件: \(componentIdentifier)")
        performCleanup()
        status = .cleaned
        print("🧽 组件清理完成: \(componentIdentifier)")
    }
    
    /// 执行具体的清理逻辑（子类重写）
    func performCleanup() {
        // 默认实现：空操作
    }
    
    /// 获取组件的当前状态
    func getComponentStatus() -> ComponentStatus {
        return status
    }
    
    // MARK: - 辅助方法
    
    /// 记录日志信息
    /// - Parameters:
    ///   - message: 日志消息
    ///   - level: 日志级别
    func log(_ message: String, level: LogLevel = .info) {
        let timestamp = DateFormatter.localizedString(from: Date(), dateStyle: .none, timeStyle: .medium)
        let levelSymbol = level.symbol
        
        print("[\(timestamp)] [\(levelSymbol)] [\(componentIdentifier)] \(message)")
    }
    
    /// 检查组件是否已初始化
    /// - Returns: 如果已初始化返回 true
    func isInitialized() -> Bool {
        switch status {
        case .initialized:
            return true
        default:
            return false
        }
    }
    
    /// 检查组件是否准备就绪
    /// - Returns: 如果准备就绪返回 true
    func isReady() -> Bool {
        return status == .initialized
    }
    
    /// 获取组件的详细信息
    /// - Returns: 组件信息字典
    func getComponentInfo() -> [String: Any] {
        return [
            "identifier": componentIdentifier,
            "phase": lifecyclePhase.rawValue,
            "phaseChinese": lifecyclePhase.chineseDescription,
            "priority": priority,
            "status": status.chineseDescription,
            "initializationTime": initializationTime?.description ?? "未初始化",
            "lastError": lastError?.localizedDescription ?? "无"
        ]
    }
    
    // MARK: - 内部错误类型
    
    /// 组件初始化错误
    enum ComponentInitializationError: Error, LocalizedError {
        case initializationFailed
        case dependencyMissing
        case configurationInvalid
        
        var errorDescription: String? {
            switch self {
            case .initializationFailed:
                return "组件初始化失败"
            case .dependencyMissing:
                return "缺少必要的依赖组件"
            case .configurationInvalid:
                return "配置信息无效"
            }
        }
    }
}

/// 日志级别枚举
enum LogLevel: Int, CaseIterable {
    case debug = 0
    case info = 1
    case warning = 2
    case error = 3
    
    /// 获取日志级别的符号
    var symbol: String {
        switch self {
        case .debug:
            return "🔍"
        case .info:
            return "ℹ️"
        case .warning:
            return "⚠️"
        case .error:
            return "❌"
        }
    }
    
    /// 获取日志级别的中文名称
    var chineseName: String {
        switch self {
        case .debug:
            return "调试"
        case .info:
            return "信息"
        case .warning:
            return "警告"
        case .error:
            return "错误"
        }
    }
}