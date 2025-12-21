//
//  LifecycleProtocols.swift
//  Swift生命周期组件化项目
//
//  生命周期协议定义
//  定义了应用程序生命周期管理的核心协议
//

import Foundation

/// 生命周期阶段枚举
/// 定义了应用程序启动过程中各个生命周期阶段
enum LifecyclePhase: String, CaseIterable {
    /// 初始化阶段 - 应用启动时的基础设置
    case initialization = "initialization"
    
    /// 配置阶段 - 环境配置和功能设置
    case configuration = "configuration"
    
    /// 数据层初始化 - 数据库和存储相关
    case dataLayer = "dataLayer"
    
    /// 网络层初始化 - 网络配置和API客户端
    case networkLayer = "networkLayer"
    
    /// UI初始化 - 界面框架和主题设置
    case uiSetup = "uiSetup"
    
    /// 安全验证 - 权限和安全策略
    case security = "security"
    
    /// 日志系统 - 监控和日志记录
    case logging = "logging"
    
    /// 应用就绪 - 所有组件准备完成
    case appReady = "appReady"
    
    /// 生命周期阶段的中文描述
    var chineseDescription: String {
        switch self {
        case .initialization:
            return "初始化阶段"
        case .configuration:
            return "配置阶段"
        case .dataLayer:
            return "数据层初始化"
        case .networkLayer:
            return "网络层初始化"
        case .uiSetup:
            return "UI初始化"
        case .security:
            return "安全验证"
        case .logging:
            return "日志系统"
        case .appReady:
            return "应用就绪"
        }
    }
    
    /// 获取阶段的执行顺序（数值越小执行越早）
    var executionOrder: Int {
        switch self {
        case .initialization: return 1
        case .configuration: return 2
        case .dataLayer: return 3
        case .networkLayer: return 4
        case .uiSetup: return 5
        case .security: return 6
        case .logging: return 7
        case .appReady: return 8
        }
    }
}

/// 生命周期组件协议
/// 所有组件必须实现的协议，定义了生命周期管理的基本接口
protocol LifecycleComponent: AnyObject {
    
    /// 组件的唯一标识符
    var componentIdentifier: String { get }
    
    /// 组件的生命周期阶段
    var lifecyclePhase: LifecyclePhase { get }
    
    /// 组件的优先级（数值越大优先级越高）
    var priority: Int { get }
    
    /// 执行组件的初始化操作
    /// - Returns: 初始化是否成功
    func initialize() -> Bool
    
    /// 执行组件的清理操作
    func cleanup()
    
    /// 获取组件的当前状态
    func getComponentStatus() -> ComponentStatus
}

/// 组件状态枚举
/// 描述组件在其生命周期中的不同状态
enum ComponentStatus {
    /// 未初始化状态
    case uninitialized
    
    /// 正在初始化
    case initializing
    
    /// 初始化完成
    case initialized
    
    /// 初始化失败
    case failed(error: Error)
    
    /// 已清理状态
    case cleaned
    
    /// 获取状态的中文描述
    var chineseDescription: String {
        switch self {
        case .uninitialized:
            return "未初始化"
        case .initializing:
            return "正在初始化"
        case .initialized:
            return "初始化完成"
        case .failed(let error):
            return "初始化失败: \(error.localizedDescription)"
        case .cleaned:
            return "已清理"
        }
    }
}

/// 生命周期事件协议
/// 定义了生命周期事件的处理接口
protocol LifecycleEventHandler {
    
    /// 处理生命周期开始事件
    /// - Parameter phase: 当前生命周期阶段
    func onLifecyclePhaseStarted(_ phase: LifecyclePhase)
    
    /// 处理生命周期结束事件
    /// - Parameter phase: 当前生命周期阶段
    func onLifecyclePhaseCompleted(_ phase: LifecyclePhase)
    
    /// 处理生命周期错误事件
    /// - Parameters:
    ///   - phase: 当前生命周期阶段
    ///   - error: 发生的错误
    func onLifecyclePhaseError(_ phase: LifecyclePhase, error: Error)
}