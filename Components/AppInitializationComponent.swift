//
//  AppInitializationComponent.swift
//  Swift生命周期组件化项目
//
//  应用初始化组件
//  负责应用程序启动时的基础设置和核心依赖注入
//

import Foundation

/// 应用初始化组件
/// 负责应用程序启动时的基础设置，包括：
/// - 应用程序基本信息设置
/// - 核心依赖注入
/// - 基础目录结构创建
/// - 系统参数配置
class AppInitializationComponent: BaseComponent {
    
    // MARK: - 属性
    
    override var lifecyclePhase: LifecyclePhase {
        return .initialization
    }
    
    override var priority: Int {
        return 100 // 最高优先级
    }
    
    /// 应用程序信息
    private var appInfo: AppInfo?
    
    /// 系统配置
    private var systemConfig: SystemConfig?
    
    // MARK: - 生命周期方法
    
    /// 执行具体的初始化逻辑
    override func performInitialization() -> Bool {
        print("  📱 开始初始化应用程序基本信息...")
        
        // 1. 初始化应用程序信息
        if !initializeAppInfo() {
            return false
        }
        
        // 2. 配置系统参数
        if !configureSystemParameters() {
            return false
        }
        
        // 3. 创建必要的目录结构
        if !createDirectoryStructure() {
            return false
        }
        
        // 4. 初始化依赖注入容器
        if !initializeDIContainer() {
            return false
        }
        
        print("  ✅ 应用程序初始化完成")
        return true
    }
    
    /// 初始化应用程序基本信息
    /// - Returns: 初始化是否成功
    private func initializeAppInfo() -> Bool {
        print("    📋 加载应用程序基本信息...")
        
        appInfo = AppInfo(
            bundleIdentifier: Bundle.main.bundleIdentifier ?? "com.example.app",
            version: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0",
            buildNumber: Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1",
            name: Bundle.main.infoDictionary?["CFBundleName"] as? String ?? "SwiftApp"
        )
        
        log("应用信息: \(appInfo!.name) v\(appInfo!.version) (Build: \(appInfo!.buildNumber))")
        log("Bundle ID: \(appInfo!.bundleIdentifier)")
        
        return true
    }
    
    /// 配置系统参数
    /// - Returns: 配置是否成功
    private func configureSystemParameters() -> Bool {
        print("    ⚙️ 配置系统参数...")
        
        systemConfig = SystemConfig(
            maximumConcurrentOperations: 10,
            cacheSizeLimit: 100 * 1024 * 1024, // 100MB
            timeoutInterval: 30.0,
            userDefaultsSynchronizationEnabled: true
        )
        
        // 配置应用程序支持的多线程并发数
        if #available(iOS 12.0, *) {
            // iOS 12+ 可以使用新的并发API
            log("使用现代并发API")
        }
        
        log("系统参数配置完成")
        return true
    }
    
    /// 创建必要的目录结构
    /// - Returns: 目录创建是否成功
    private func createDirectoryStructure() -> Bool {
        print("    📁 创建目录结构...")
        
        let fileManager = FileManager.default
        let homeDirectory = NSHomeDirectory()
        
        // 创建应用程序数据目录
        let directories = [
            "\(homeDirectory)/Documents",
            "\(homeDirectory)/Documents/Cache",
            "\(homeDirectory)/Documents/Logs",
            "\(homeDirectory)/Documents/Temp"
        ]
        
        for directory in directories {
            if !fileManager.fileExists(atPath: directory) {
                do {
                    try fileManager.createDirectory(atPath: directory, withIntermediateDirectories: true, attributes: nil)
                    log("创建目录: \(directory)")
                } catch {
                    log("创建目录失败: \(directory), 错误: \(error.localizedDescription)", level: .error)
                    return false
                }
            }
        }
        
        log("目录结构创建完成")
        return true
    }
    
    /// 初始化依赖注入容器
    /// - Returns: 初始化是否成功
    private func initializeDIContainer() -> Bool {
        print("    💉 初始化依赖注入容器...")
        
        // 这里可以初始化一个简单的依赖注入容器
        // 实际项目中可能使用第三方库如 Swinject
        
        // 模拟依赖注册
        log("注册核心服务依赖...")
        log("注册数据层依赖...")
        log("注册网络层依赖...")
        
        return true
    }
    
    /// 执行清理操作
    override func performCleanup() {
        print("  🧹 清理应用初始化组件...")
        
        // 清理临时数据
        appInfo = nil
        systemConfig = nil
        
        log("应用初始化组件清理完成")
    }
}

/// 应用程序信息结构体
struct AppInfo {
    let bundleIdentifier: String
    let version: String
    let buildNumber: String
    let name: String
    
    var fullVersion: String {
        return "\(version) (\(buildNumber))"
    }
}

/// 系统配置结构体
struct SystemConfig {
    let maximumConcurrentOperations: Int
    let cacheSizeLimit: Int64
    let timeoutInterval: TimeInterval
    let userDefaultsSynchronizationEnabled: Bool
}